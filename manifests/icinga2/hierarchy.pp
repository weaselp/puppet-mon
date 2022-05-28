# Set up zones and endpoints config on all icinga2 hosts.
class mon::icinga2::hierarchy (
) {
  assert_private()
  if ! defined(Class['mon']) {
    fail('You must include the mon base class first.')
  }

  if $mon::icinga2_is_master {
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
  Icinga2::Object::Endpoint <<| title != $trusted['certname'] and tag == "mon::icinga2::from-${mon::icinga2_parent_zone}" |>>
  ## Nodes need to know about their children, but don't include other masters yet again
  Icinga2::Object::Endpoint <<| title != $trusted['certname'] and tag == "mon::icinga2::to-${my_zone}" and tag != 'mon::icinga2::from-master' |>> { host => undef, }


  # Everybody should know about their own zone
  Icinga2::Object::Zone <<| title == $my_zone |>>
  # And all the global zones
  Icinga2::Object::Zone <<| global == true |>>
  # And their parent zone
  Icinga2::Object::Zone <<| tag == "mon::icinga2::from-${mon::icinga2_parent_zone}" |>>
  # And their child zones
  Icinga2::Object::Zone <<| tag == "mon::icinga2::to-${my_zone}" |>>


  ## Export hierarchy objects
  ########
  $export_tags = [
    "mon::icinga2::to-${mon::icinga2_parent_zone}",
    "mon::icinga2::from-${my_zone}",
  ]

  @@icinga2::object::endpoint { $trusted['certname']:
    tag          => $export_tags,
    host         => $trusted['certname'],
    log_duration => $log_duration,
  }

  if ! $mon::icinga2_is_master {
    @@icinga2::object::zone { $my_zone:
      tag       => $export_tags,
      endpoints => [ $trusted['certname'] ],
      parent    => $mon::icinga2_parent_zone,
    }
  } elsif $mon::icinga2_is_primary {
    @@icinga2::object::zone { $my_zone:
      tag       => $export_tags,
      endpoints => $mon::icinga2_masters,
    }

    @@icinga2::object::zone { 'global-templates':
      global => true,
    }
  }
}
