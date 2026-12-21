# frozen_string_literal: true

require 'spec_helper_acceptance'

var_net_snmp = (fact('os.family') == 'Debian') ? '/var/lib/snmp' : '/var/lib/net-snmp'

describe 'snmp::snmpv3_user for snmptrapd' do
  it 'creates the user idempotently' do
    pp = %(
      class { 'snmp':
        manage_client       => true,
        snmp_config         => ['mibs :'],
        trap_service_ensure => 'running',
        trap_service_enable => true,
        snmptrapd_config    => ['authUser log mytrapuser'],
      }
      snmp::snmpv3_user { 'mytrapuser':
        authpass => 'mytrapauthpass',
        privpass => 'mytrapprivpass',
        daemon   => 'snmptrapd',
      }
    )
    apply_manifest(pp, catch_failures: true)
    apply_manifest(pp, catch_changes: true)
  end

  describe file("#{var_net_snmp}/snmptrapd.conf") do
    it { is_expected.to contain 'usmUser ' }
  end

  describe file("#{var_net_snmp}/snmpd.conf") do
    it { is_expected.not_to contain 'mytrapuser' }
  end
end
