# Set up zones and endpoints config on all icinga2 hosts.
class mon::icinga2::firewall (
) {
  assert_private()
  assert_type(Boolean, $mon::icinga2::is_master)

  $my_addresses = $facts['networking']['interfaces'].map |$if, $data| {
    pick($data['bindings'],[]).map |$binding| {
      $binding['address']
    } +
    pick($data['bindings6'],[]).map |$binding| {
      # old debian.org puppet does not have that
      #if $binding['scope6'] == 'global' {
        $binding['address']
      #}
    }
  }.flatten().delete_undef_values().unique().filter |$addr| {
    true
    and ! ip_in_cidr($addr, '127.0.0.0/8') # IPv4 localhost [RFC6890]
    and ! ip_in_cidr($addr, '::1/128')     # IPv6 localhost [RFC6890]
    and ! ip_in_cidr($addr, '169.254.0.0/16') # IPv4 link local [RFC6890]
    and ! ip_in_cidr($addr, 'fe80::/10')      # IPv6 link local [RFC6890]
  }

  # Set up firewalling
  case $mon::icinga2::firewall {
    'nft': {
      nft::chain{ 'icinga2api': }
      nft::simple{ 'allow-icinga2api': dport => 5665, action => 'jump icinga2api' }

      unless ($mon::icinga2::is_primary) {
        if $mon::icinga2::parent_zone == 'master' {
          $nft_export_tags = $mon::icinga2::icinga2_masters.map |$h| { "to-${h}" }
        } else {
          $nft_export_tags = [ "to-${mon::icinga2::parent_zone}" ]
        }
        @@nft::simple{ "icinga2-access-${trusted['certname']}":
          tag   => $nft_export_tags,
          saddr => $my_addresses,
          chain => 'icinga2api',
        }
      }
    }
    'ferm': {
      ferm::rule::chain { 'icinga2api':
        description => 'chain for icinga2api access',
      }
      ferm::rule::simple { 'allow-icinga2api':
        port   => 5665,
        target => 'icinga2api',
      }
      Ferm::Rule::Simple <<| tag == "mon::icinga2::hierarchy::icinga2api-firewall::to-${trusted['certname']}" |>>


      unless ($mon::icinga2::is_primary) {
        if $mon::icinga2::parent_zone == 'master' {
          $nft_export_tags = $mon::icinga2::icinga2_masters.map |$h| { "mon::icinga2::hierarchy::icinga2api-firewall::to-${h}" }
        } else {
          $nft_export_tags = [ "mon::icinga2::hierarchy::icinga2api-firewall::to-${mon::icinga2::parent_zone}" ]
        }
        @@ferm::rule::simple{ "icinga2-access-${trusted['certname']}":
          tag   => $nft_export_tags,
          saddr => $my_addresses,
          chain => 'icinga2api',
        }
      }
    }
    default: {}
  }
}
