# frozen_string_literal: true

require 'spec_helper'

describe 'snmpv3_user' do
  # usmUser lines as stored by Net-SNMP 5.9.3 for
  # `createUser <user> SHA-384 "myauthpass" AES "myprivpass"` and
  # `createUser <user> SHA-512 "myauthpass" AES-256 "myprivpass"`
  let(:engine) { '0x80001f8880e33d607651c4286b00000000' }
  let(:sha384_authhash) { '0x3b5b22f30a9f871e71bb63df25bc0ab3820171cc6eb6e8dd8305d2dbad0cd46bb1b008a730f7736ebfbbb5110c80338c' }
  let(:sha384_privhash) { '0xcae78a4b282cc384068c36faa944b184' }
  let(:sha512_authhash) { '0xb6468db9690768928cb558c0d9e54114211993be9ad384b261c6185141bd1ab661a4225e6af45f680aabf4a00f7a8770c56a55931558d42b267103d67f654b70' }
  let(:sha512_privhash) { '0xa27b43ace654d0d76c425854d17cffee4dc36effe0b81a85af1bd0090474ff47' }

  before do
    Facter.clear
    allow(Facter.fact(:os)).to receive(:value).and_return('family' => 'Debian')
    allow(File).to receive(:readlines).and_call_original
    content = [
      "usmUser 1 3 #{engine} \"sha384user\" \"sha384user\" NULL .1.3.6.1.6.3.10.1.1.6 #{sha384_authhash} .1.3.6.1.6.3.10.1.2.4 #{sha384_privhash} \"\"\n",
      "usmUser 1 3 #{engine} \"sha512user\" \"sha512user\" NULL .1.3.6.1.6.3.10.1.1.7 #{sha512_authhash} .1.3.6.1.4.1.14832.1.4 #{sha512_privhash} \"\"\n",
    ]
    allow(File).to receive(:readlines).with('/var/lib/snmp/snmpd.conf').and_return(content)
  end

  after { Facter.clear }

  it 'parses SHA-384 and SHA-512 users' do
    expect(Facter.fact(:snmpv3_user).value).to eq(
      'sha384user' => {
        'engine' => engine,
        'authproto' => 'usmHMAC256SHA384AuthProtocol',
        'authhash' => sha384_authhash,
        'privproto' => 'usmAESPrivProtocol',
        'privhash' => sha384_privhash,
      },
      'sha512user' => {
        'engine' => engine,
        'authproto' => 'usmHMAC384SHA512AuthProtocol',
        'authhash' => sha512_authhash,
        'privproto' => 'usmAES256PrivProtocol',
        'privhash' => sha512_privhash,
      },
    )
  end
end
