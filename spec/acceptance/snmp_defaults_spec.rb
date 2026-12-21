# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'snmp class with traditional access control' do
  it 'installs snmpd idempotently' do
    pp = %(
      class { 'snmp':
        manage_client => true,
        snmp_config   => ['defVersion 2c', 'defCommunity public', 'mibs :'],
        location      => 'Server Room',
        contact       => 'ops@example.com',
        extends       => ['hello /bin/echo hello'],
      }
    )
    apply_manifest(pp, catch_failures: true)
    apply_manifest(pp, catch_changes: true)
  end

  describe service('snmpd') do
    it { is_expected.to be_enabled }
    it { is_expected.to be_running }
  end

  describe service('snmptrapd') do
    it { is_expected.not_to be_running }
  end

  describe command('snmpget -v 2c -c public 127.0.0.1 .1.3.6.1.2.1.1.6.0 .1.3.6.1.2.1.1.4.0') do
    its(:stdout) { is_expected.to match %r{STRING: "Server Room"} }
    its(:stdout) { is_expected.to match %r{STRING: "ops@example.com"} }
    its(:exit_status) { is_expected.to eq 0 }
  end

  # IPv6, and defVersion and defCommunity from the managed snmp.conf
  ['-v 2c -c public udp6:[::1]', '127.0.0.1'].each do |args|
    describe command("snmpget #{args} .1.3.6.1.2.1.1.6.0") do
      its(:stdout) { is_expected.to match %r{STRING: "Server Room"} }
      its(:exit_status) { is_expected.to eq 0 }
    end
  end

  describe command('snmpget -v 2c -c wrong -r 0 -t 1 127.0.0.1 .1.3.6.1.2.1.1.6.0') do
    its(:exit_status) { is_expected.not_to eq 0 }
  end

  # NET-SNMP-EXTEND-MIB::nsExtendOutput1Line."hello"
  describe command('snmpget -v 2c -c public 127.0.0.1 .1.3.6.1.4.1.8072.1.3.2.3.1.1.5.104.101.108.108.111') do
    its(:stdout) { is_expected.to match %r{STRING: "?hello"?} }
    its(:exit_status) { is_expected.to eq 0 }
  end
end
