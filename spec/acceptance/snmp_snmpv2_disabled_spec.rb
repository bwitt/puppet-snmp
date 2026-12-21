# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'snmp class with snmpv2_enable => false' do
  it 'installs snmpd idempotently' do
    pp = %(
      class { 'snmp':
        manage_client => true,
        snmp_config   => ['mibs :'],
        snmpv2_enable => false,
        snmpd_config  => ['rouser myv3user authPriv -V systemview'],
      }
      snmp::snmpv3_user { 'myv3user':
        authpass => 'myauthpass',
        privpass => 'myprivpass',
      }
    )
    apply_manifest(pp, catch_failures: true)
    apply_manifest(pp, catch_changes: true)
  end

  describe file('/etc/snmp/snmpd.conf') do
    it { is_expected.not_to contain 'rocommunity' }
    it { is_expected.not_to contain 'com2sec' }
  end

  ['127.0.0.1', 'udp6:[::1]'].each do |agent|
    describe command("snmpget -v 2c -c public #{agent} .1.3.6.1.2.1.1.5.0") do
      its(:exit_status) { is_expected.not_to eq 0 }
    end
  end

  describe command('snmpget -v 3 -u myv3user -l authPriv -a SHA -A myauthpass -x AES -X myprivpass 127.0.0.1 .1.3.6.1.2.1.1.5.0') do
    its(:exit_status) { is_expected.to eq 0 }
  end
end
