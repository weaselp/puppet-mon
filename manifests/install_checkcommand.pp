# Install a check script on a host
#
# The check name is given by check_command, which defaults to the resource title.
#
# If a class by that name exists in any of the mon::checkcommand_classname_prefixes,
# then we include that class.  Otherwise, we try to install the file in
# $mon::monitoring_home/bin/ from the sources in mon::checkcommand_sources.
#
# @param check_command
#   Icinga check command for this service
# @param include_check_class
#   Attempt to include the check class first, if it exists.
#   If set to false, will only install the check file, even if a class exists.
#
# TODO: somebody needs to take care of wrapping this all in ensure_resource when
# multiple instances ask for a command to be installed.
define mon::install_checkcommand (
  Pattern[/\A[a-zA-Z0-9_]+\z/] $check_command = $title,
  Boolean $include_check_class = true,
) {
  if ! defined(Class['mon']) {
    fail('You must include the mon base class first.')
  }

  if $include_check_class {
    $potential_class_names = $mon::all_checkcommand_classname_prefixes.map |$prefix| {
      "${prefix}::${check_command}"
    }
    $defined_class_names = $potential_class_names.filter |$cn| { defined($cn) }
  }

  if $include_check_class and ! $defined_class_names.empty() {
    include $defined_class_names[0]
  } else {
    $potential_source_names = $mon::all_checkcommand_sources.map |$prefix| {
      "${prefix}/${check_command}"
    }
    file { "${mon::monitoring_home}/bin/${check_command}":
      mode   => '0555',
      owner  => 'root',
      group  => 'root',
      source => $potential_source_names,
    }
  }
}
