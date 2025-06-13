# frozen_string_literal: true

require 'spec_helper'

describe 'mon::icinga2::hierarchy::node_and_subtree_exported' do
  let(:title) { 'namevar' }
  let(:params) do
    {}
  end

  on_supported_os.each do |os, os_facts|
    context "on #{os}" do
      let(:facts) { os_facts }

      it { is_expected.to compile }
    end
  end
end
