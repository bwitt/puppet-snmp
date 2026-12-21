# frozen_string_literal: true

require 'spec_helper_acceptance'

case fact('os.family')
when 'Debian'
  package_name = 'snmpd'
  var_net_snmp = '/var/lib/snmp'
else
  package_name = 'net-snmp'
  var_net_snmp = '/var/lib/net-snmp'
end

describe 'snmp class with ensure => absent' do
  context 'when removing an installed snmpd' do
    it 'installs snmpd' do
      pp = %(
        class { 'snmp':
          trap_service_ensure => 'running',
        }
        snmp::snmpv3_user { 'myuser':
          authpass => 'myauthpass',
        }
      )
      apply_manifest(pp, catch_failures: true)
    end

    it 'removes snmpd idempotently' do
      pp = %(
        class { 'snmp':
          ensure => 'absent',
        }
        snmp::snmpv3_user { 'myuser':
          authpass => 'myauthpass',
        }
      )
      apply_manifest(pp, catch_failures: true)
      apply_manifest(pp, catch_changes: true)
    end

    describe package(package_name) do
      it { is_expected.not_to be_installed }
    end

    %w[snmpd snmptrapd].each do |p|
      describe process(p) do
        it { is_expected.not_to be_running }
      end
    end

    %w[/etc/snmp/snmpd.conf /etc/snmp/snmptrapd.conf /etc/systemd/system/snmpd.service.d/snmpd.conf /etc/systemd/system/snmptrapd.service.d/snmptrapd.conf].each do |f|
      describe file(f) do
        it { is_expected.not_to exist }
      end
    end

    # On Debian the directory is shipped by libsnmp-base
    describe file(var_net_snmp) do
      if fact('os.family') == 'Debian'
        it { is_expected.to be_directory }
      else
        it { is_expected.not_to exist }
      end
    end
  end

  context 'when installing again after removal' do
    it 'installs snmpd idempotently' do
      pp = %(
        class { 'snmp': }
      )
      apply_manifest(pp, catch_failures: true)
      apply_manifest(pp, catch_changes: true)
    end

    describe process('snmpd') do
      it { is_expected.to be_running }
    end
  end
end
