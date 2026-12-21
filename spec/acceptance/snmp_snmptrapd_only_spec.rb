# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'snmp class running only snmptrapd' do
  it 'installs snmptrapd idempotently' do
    pp = %(
      class { 'snmp':
        service_ensure      => 'stopped',
        service_enable      => false,
        trap_service_ensure => 'running',
        trap_service_enable => true,
      }
    )
    apply_manifest(pp, catch_failures: true)
    apply_manifest(pp, catch_changes: true)
  end

  describe service('snmpd') do
    it { is_expected.not_to be_running }
    it { is_expected.not_to be_enabled }
  end

  describe service('snmptrapd') do
    it { is_expected.to be_running }
    it { is_expected.to be_enabled }
  end
end
