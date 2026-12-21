# frozen_string_literal: true

require 'spec_helper'

describe 'snmptrapd_snmpv3_user' do
  # usmUser line as stored by Net-SNMP 5.9.3 snmptrapd for
  # `createUser trapuser SHA "mytrapauthpass" AES "mytrapprivpass"`
  let(:engine) { '0x80001f8880fba0544b53c4286b00000000' }
  let(:authhash) { '0xdd303e938a6220954c80beda44b6e650f9637143' }
  let(:privhash) { '0x8dbba9ac2be96e5a7742f5d427dd890a' }

  before do
    Facter.clear
    allow(Facter.fact(:os)).to receive(:value).and_return('family' => 'Debian')
    allow(File).to receive(:readlines).and_call_original
    allow(File).to receive(:readlines).with('/var/lib/snmp/snmpd.conf').and_return([])
    allow(File).to receive(:readlines).with('/var/lib/snmp/snmptrapd.conf').and_return(
      ["usmUser 1 3 #{engine} \"trapuser\" \"trapuser\" NULL .1.3.6.1.6.3.10.1.1.3 #{authhash} .1.3.6.1.6.3.10.1.2.4 #{privhash} \"\"\n"],
    )
  end

  after { Facter.clear }

  it 'reads the users from the snmptrapd persistent configuration' do
    expect(Facter.fact(:snmptrapd_snmpv3_user).value).to eq(
      'trapuser' => {
        'engine' => engine,
        'authproto' => 'usmHMACSHA1AuthProtocol',
        'authhash' => authhash,
        'privproto' => 'usmAESPrivProtocol',
        'privhash' => privhash,
      },
    )
  end

  it 'does not report snmptrapd users in snmpv3_user' do
    expect(Facter.fact(:snmpv3_user).value).to eq({})
  end
end
