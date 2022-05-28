# Set base variables and configure things common
# to all devices that install an icinga agent, satellite, or master.
#
# @param icinga2_masters List of hosts that are icinga2 masters (one or two)
# @param parent_zone     The parent zone (unless this node is a master already)
# @param icinga_ca_host_fingerprint
#  The fingerprint of the host ssl certificate on the primary for passing
#  on to icinga2::feature::api.
# @param firewall
#  The type of firewalling to use for icinga api access etc
# @param ssl_ticket_salt
#  Ticket salt for authenticating ssl certificate signing requests
# @param ido_db_password
#  Password for the DB user for the IDO DB
#  Only needed on the master
# @param icingaweb_api_password
#  Password for icingaweb's API access.
#  Only needed on the master
# @param icingaweb_roles
#  Dictionary of icingaweb roles with their privileges.
#  Cf. icingaweb2::config::role
#  Only needed on the master
#
# @param checkcommands
#  Data to create a set of icinga2::object::checkcommand instances iff we are the primary master.
#  For each check, the mon_meta hash key is removed, if it exists.
# @param checks
#  List of checks to instantiate on this system.  Key from check class to a hash
#  of check name and parameters.
# @param monitoring_home
#  Directory where check scripts are installed to
class mon::icinga2 (
  Array[Stdlib::Host, 1, 2]     $icinga2_masters,
  Stdlib::Host                  $parent_zone = 'master',
  Optional[String]              $icinga_ca_host_fingerprint = undef,
  Optional[Enum['ferm', 'nft']] $firewall = undef,

  Optional[String] $ssl_ticket_salt = undef,
  Optional[String] $ido_db_password = undef,
  Optional[String] $icingaweb_api_password = undef,
  Hash[String, Hash[String,String]] $icingaweb_roles = {},

  Hash[String, Hash] $checks = {},
  Hash[String, Hash] $checkcommands = {},
  Stdlib::AbsolutePath $monitoring_home = '/opt/monitoring',
) {
  $is_master = $trusted['certname'] in $icinga2_masters
  $is_primary = $trusted['certname'] == $icinga2_masters[0] # sets up master zone

  if ($is_master and $parent_zone != 'master') {
    fail('master nodes should not change parent_zone name away from master.')
  }

  ensure_packages(['monitoring-plugins'])

  mon::misc::add_info_fact { "mon::check::disk/${title}":
    data => {
      'icinga2_masters' => $icinga2_masters,
    },
  }

  class{ 'mon::icinga2::firewall':
  }

  file { [
    '/etc/icinga2/conf.d',
    '/etc/icinga2/zones.d',
    $monitoring_home,
    "${monitoring_home}/bin"
    ]:
    ensure  => directory,
    force   => true,
    recurse => true,
    purge   => true,
    owner   => 'root',
    group   => 'root',
    mode    => '0755'
  }

  if $is_master {
    class{ 'mon::icinga2::master':
      ido_db_password        => $ido_db_password,
      icingaweb_api_password => $icingaweb_api_password,
    }
  } else {
    class{ 'mon::icinga2::agent':
    }
  }
  class{ 'mon::icinga2::hierarchy':
  }

  if $is_primary {
    $checkcommands.each |$check_name, $data| {
      icinga2::object::checkcommand{
        $check_name :
          * => $data.filter |$key, $val| { $key != 'mon_meta' },
          ;
        default:
          command => ["${monitoring_home}/bin/${check_name}"],
          target  => '/etc/icinga2/zones.d/global-templates/checkcommands.conf',
          ;
      }
    }
  }

  include mon::services

  $checks.each|$check_type, $check_definitions| {
    if defined("mon::${check_type}") {
      create_resources("mon::${check_type}", $check_definitions)
    } else {
      fail("Check type mon::${check_type} not found")
    }
  }
}
