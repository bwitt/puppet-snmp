# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'snmp class with VACM only' do
  it 'installs snmpd idempotently' do
    pp = %(
      class { 'snmp':
        manage_client => true,
        snmp_config   => ['mibs :'],
        ro_community  => [],
        ro_community6 => [],
        com2sec       => ['mySecName 127.0.0.1 myCommunity'],
        com2sec6      => [],
        groups        => ['myGroup v2c mySecName'],
        views         => ['myView included .1.3.6.1.2.1.1'],
        accesses      => ['myGroup "" any noauth exact myView none none'],
      }
    )
    apply_manifest(pp, catch_failures: true)
    apply_manifest(pp, catch_changes: true)
  end

  describe file('/etc/snmp/snmpd.conf') do
    it { is_expected.not_to contain 'rocommunity' }
    it { is_expected.to contain 'com2sec mySecName 127.0.0.1 myCommunity' }
  end

  describe command('snmpget -v 2c -c myCommunity 127.0.0.1 .1.3.6.1.2.1.1.6.0') do
    its(:stdout) { is_expected.to match %r{STRING: "Unknown"} }
    its(:exit_status) { is_expected.to eq 0 }
  end

  # outside of myView
  describe command('snmpget -v 2c -c myCommunity 127.0.0.1 .1.3.6.1.2.1.25.1.1.0') do
    its(:stdout) { is_expected.to match %r{No Such Object} }
  end

  describe command('snmpget -v 2c -c public -r 0 -t 1 127.0.0.1 .1.3.6.1.2.1.1.6.0') do
    its(:exit_status) { is_expected.not_to eq 0 }
  end
end
