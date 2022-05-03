# Set up zones and endpoints config on all icinga2 hosts.
class mon::icinga2::hierarchy (
) {
  assert_private()
  assert_type(Boolean, $mon::icinga2::is_master)

  if $mon::icinga2::is_master {
    $log_duration = undef
    $my_zone = 'master'
  } else {
    $log_duration = 0
    $my_zone = $trusted['certname']
  }

  ## Collect hierarchy objects that we want here
  ########

  # Everybody should know about themselves
  Icinga2::Object::Endpoint <<| title == $trusted['certname'] |>> # do not overwrite values here, as it will change the export too!
  ## Nodes need to know about their parent zone.  On masters, this includes the other master.
  Icinga2::Object::Endpoint <<| title != $trusted['certname'] and tag == "mon::icinga2::from-${mon::icinga2::parent_zone}" |>>
  ## Nodes need to know about their children, but don't include other masters yet again
  Icinga2::Object::Endpoint <<| title != $trusted['certname'] and tag == "mon::icinga2::to-${my_zone}" and tag != 'mon::icinga2::from-master' |>> { host => undef, }


  # Everybody should know about their own zone
  Icinga2::Object::Zone <<| title == $my_zone |>>
  # And all the global zones
  Icinga2::Object::Zone <<| global == true |>>
  # And their parent zone
  Icinga2::Object::Zone <<| tag == "mon::icinga2::from-${mon::icinga2::parent_zone}" |>>
  # And their child zones
  Icinga2::Object::Zone <<| tag == "mon::icinga2::to-${my_zone}" |>>


  ## Export hierarchy objects
  ########
  $export_tags = [
    "mon::icinga2::to-${mon::icinga2::parent_zone}",
    "mon::icinga2::from-${my_zone}",
  ]

  @@icinga2::object::endpoint { $trusted['certname']:
    tag          => $export_tags,
    host         => $facts['ipaddress6'],
    log_duration => $log_duration,
  }

  if ! $mon::icinga2::is_master {
    @@icinga2::object::zone { $my_zone:
      tag       => $export_tags,
      endpoints => [ $trusted['certname'] ],
      parent    => $mon::icinga2::parent_zone,
    }
  } elsif $mon::icinga2::is_primary {
    @@icinga2::object::zone { $my_zone:
      tag       => $export_tags,
      endpoints => $mon::icinga2::icinga2_masters,
    }

    @@icinga2::object::zone { 'global-templates':
      global => true,
    }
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
          saddr => $facts['ipaddress6'],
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
          saddr => $facts['ipaddress6'],
          chain => 'icinga2api',
        }
      }
    }
    default: {}
  }
}
