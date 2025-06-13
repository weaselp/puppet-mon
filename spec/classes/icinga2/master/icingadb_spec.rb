# frozen_string_literal: true

require 'spec_helper'

describe 'mon::icinga2::master::icingadb' do
  on_supported_os.each do |os, os_facts|
    context "on #{os}" do
      let(:facts) { os_facts }

      it { is_expected.to compile.with_all_deps }
    end
  end
end
