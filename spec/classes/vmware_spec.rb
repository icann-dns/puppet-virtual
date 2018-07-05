require 'spec_helper'

describe 'virtual::vmware' do
  let(:node) { 'virtual::vmware.example.com' }
  let(:params) do
    {
      # packages: nil,
      # services: nil,
      # tool_box_cmd: nil,
    }
  end

  # Puppet::Util::Log.level = :debug
  # Puppet::Util::Log.newdestination(:console)
  # This will need to get moved
  # it { pp catalogue.resources }
  on_supported_os.each do |os, facts|
    context "on #{os}" do
      let(:facts) { facts }

      if facts[:kernel] == 'Linux'
        let(:services) { ['open-vm-tools'] }
        let(:toolbox_cmd) { '/usr/bin/vmware-toolbox-cmd' }

        if facts[:os]['release']['major'] == '14.04'
          let(:packages) { ['open-vm-tools', 'open-vm-dkms'] }
        else
          let(:packages) { ['open-vm-tools', 'open-vm-tools-dkms'] }
        end
      else
        let(:services) { ['vmware-guestd', 'vmware-kmod'] }
        let(:toolbox_cmd) { '/usr/local/bin/vmware-toolbox-cmd' }
        let(:packages) { ['open-vm-tools'] }
      end

      describe 'check default config' do
        it { is_expected.to compile.with_all_deps }
        it 'test packages' do
          packages.each do |package|
            is_expected.to contain_package(package)
          end
        end
        it 'test services' do
          services.each do |service|
            is_expected.to contain_service(service).with_enable(true)
          end
        end
        it do
          is_expected.to contain_exec('disable_time_sync').with(
            command: "#{toolbox_cmd} timesync disable     && ntpdate -s time.nist.gov",
            onlyif: "#{toolbox_cmd} timesync status | grep Enabled",
          )
        end
      end
      describe 'Change Defaults' do
        context 'packages' do
          before(:each) { params.merge!(packages: ['foo', 'bar']) }
          it { is_expected.to compile }
          it { is_expected.to contain_package('foo') }
          it { is_expected.to contain_package('bar') }
        end
        context 'services' do
          before(:each) { params.merge!(services: ['foo', 'bar']) }
          it { is_expected.to compile }
          it { is_expected.to contain_service('foo').with_enable(true) }
          it { is_expected.to contain_service('bar').with_enable(true) }
        end
        context 'tool_box_cmd' do
          before(:each) { params.merge!(tool_box_cmd: '/foo/bar') }
          it { is_expected.to compile }
          it do
            is_expected.to contain_exec('disable_time_sync').with(
              command: '/foo/bar timesync disable     && ntpdate -s time.nist.gov',
              onlyif: '/foo/bar timesync status | grep Enabled',
            )
          end
        end
      end
      describe 'check bad type' do
        context 'packages' do
          before(:each) { params.merge!(packages: true) }
          it { is_expected.to raise_error(Puppet::Error) }
        end
        context 'services' do
          before(:each) { params.merge!(services: true) }
          it { is_expected.to raise_error(Puppet::Error) }
        end
        context 'tool_box_cmd' do
          before(:each) { params.merge!(tool_box_cmd: true) }
          it { is_expected.to raise_error(Puppet::Error) }
        end
      end
    end
  end
end
