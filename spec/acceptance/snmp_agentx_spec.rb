# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'snmp class with agentx master' do
  it 'installs snmpd idempotently' do
    pp = %(
      class { 'snmp':
        master        => true,
        agentx_socket => '/var/agentx-test/master',
        agentx_perms  => '0660 0750 root root',
      }
    )
    apply_manifest(pp, catch_failures: true)
    apply_manifest(pp, catch_changes: true)
  end

  describe file('/etc/snmp/snmpd.conf') do
    it { is_expected.to contain 'agentXPerms 0660 0750 root root' }
  end

  describe file('/var/agentx-test/master') do
    it { is_expected.to be_socket }
    it { is_expected.to be_mode 660 }
  end

  describe file('/var/agentx-test') do
    it { is_expected.to be_directory }
    it { is_expected.to be_mode 750 }
  end
end
