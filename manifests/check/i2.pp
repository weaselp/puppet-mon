# Add a service check for a generic icinga check command
#
# @param check_command
#   Icinga check command for this service
#   If this resource title contains a slash (/), then the default value is the part before
#   the slash, else the entire title.
# @param service_name
#   Name for this service
#   If this resource title contains a slash (/), then the default value is the part after
#   the slash, else the entire title.  In either case, an initial "check_" is removed.
# @param display_name
#   A short description for this service
# @param on_target
#   Run the service check locally on the target host that is being checked
# @param worker
#   Endpoint to run this service's check from, if not from the host itself
# @param host_name
#   Icinga host that this service belongs to
# @param vars
#   Variables (and their values) to set for this object
#   (Default) values may be provided in hiera under mon::check::i2::<title>::vars.
#
# @param validate_vars
#   Validate the keys of vars against mon::icinga2_checkcommands.
# @param install_check_command
#   Force installing (or not installing) the check_command script.  If not
#   provided, we use the default from the check_command definition in hiera, or
#   more precisely in mon::icinga2_checkcommands.
define mon::check::i2 (
  String                    $check_command = if ('/' in $title) { $title.split('/')[0] } else { $title },
  String                    $service_name  = $title.regsubst(/^(.*?\/)?(check_)?/, ''),
  Optional[String]          $display_name  = undef,
  Optional[Boolean]         $on_target     = undef,
  Optional[Stdlib::Host]    $worker        = undef,
  Optional[Stdlib::Host]    $host_name     = undef,
  Icinga2::CustomAttributes $vars          = lookup(
    "mon::check::i2::${title}::vars",
    Icinga2::CustomAttributes,
    {
      'strategy'        => 'deep',
      'knockout_prefix' => '--',
    },
    {} ),

  Boolean                   $validate_vars = true,
  Optional[Boolean]         $install_check_command = undef,
) {
  if ! defined(Class['mon']) {
    fail('You must include the mon base class first.')
  }

  if $validate_vars {
    $check_prototype_types = $mon::icinga2_checkcommands.dig($check_command, 'mon_meta', 'types')
    if $check_prototype_types =~ Undef {
      fail("Did not find check_command ${check_command} or types for it in mon::icinga2_checkcommands.")
    }

    $check_prototype_types.each |$param_name, $param_type| {
      assert_type($param_type, $vars[$param_name]) |$expected, $actual| {
        fail("Check ${title}: Invalid type for variable ${param_name}.  Expected '${expected}', got '${actual}'.")
      }
    }
    $invalid_keys = $vars.keys() - $check_prototype_types.keys()
    unless $invalid_keys.empty() {
      fail("Check ${title}: Invalid variables: ${invalid_keys}.")
    }
  }

  $_on_target_from_checkcommand = $mon::icinga2_checkcommands.dig($check_command, 'mon_meta', 'on_target')
  $_on_target = pick($on_target, $_on_target_from_checkcommand, true)

  mon::icinga2::object::service { "i2::${title}" :
    check_command => $check_command,
    service_name  => $service_name,
    display_name  => $display_name,
    on_target     => $_on_target,
    worker        => $worker,
    host_name     => $host_name,
    vars          => $vars.delete_undef_values(),
  }

  $_install_check_command_from_checkcommand = $mon::icinga2_checkcommands.dig($check_command, 'mon_meta', 'install_check_command')
  $_install_check_command_default = ($check_command in $mon::icinga2_checkcommands) and
                                    ! ($mon::icinga2_checkcommands[$check_command].keys() - ['mon_meta']).empty()
  $_install_check_command = pick($install_check_command, $_install_check_command_from_checkcommand, $_install_check_command_default)
  if $_install_check_command {
    if $_on_target {
      mon::install_checkcommand { $check_command: }
    }
  }
}
