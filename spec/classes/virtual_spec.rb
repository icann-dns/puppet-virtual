require 'spec_helper'

describe 'virtual' do
  let(:node) { 'virtual.example.com' }
  let(:params) do
    {
    }
  end

  # Puppet::Util::Log.level = :debug
  # Puppet::Util::Log.newdestination(:console)
  # This will need to get moved
  # it { pp catalogue.resources }
  on_supported_os.each do |os, facts|
    context "on #{os}" do
      let(:facts) { facts.merge(virtual: 'vmware') }

      describe 'check default config' do
        it { is_expected.to compile.with_all_deps }
        it { is_expected.to contain_class('virtual') }
        it { is_expected.to contain_class('virtual::vmware') }
        if facts[:kernel] == 'Linux'
          it do
            is_expected.to contain_service('haveged').with(
              ensure: 'running',
              enable: true,
              require: 'Package[haveged]',
              subscribe: 'Package[haveged]',
            )
          end
        else
          it { is_expected.not_to contain_service('haveged') }
        end
      end
    end
  end
end
