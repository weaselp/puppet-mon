# Check one filesystem, and add that file system to the exclude list for disk_all.
#
# @param service_name
#   Name of this icinga2 service
# @param display_name
#   A short description of this service
#
# @param wfree
#   Exit with WARNING status if less than INTEGER units of disk are free or Exit with WARNING status if less than PERCENT of disk space is free
# @param cfree
#   Exit with CRITICAL status if less than INTEGER units of disk are free or Exit with CRITCAL status if less than PERCENT of disk space is free
#
# @param partitions
#   Path or partition (may be repeated), defaults to the resource title.
# @param include_type
#   Check only filesystems of indicated type (may be repeated)
# @param ereg_path
#   Regular expression for path or partition (may be repeated)
# @param eregi_path
#   Case insensitive regular expression for path/partition (may be repeated)
#
# @param inode_cfree
#   Exit with CRITICAL status if less than PERCENT of inode space is free
# @param inode_wfree
#   Exit with WARNING status if less than PERCENT of inode space is free
#
# @param units
#   Choose bytes, kB, MB, GB, TB (default: MB)
#
# @param errors_only
#   Display only devices/mountpoints with errors
#
# @param ignore_in_disk_all
#   Automatically add the filesystem mount point or type or regex to the list of
#   elements ignored by the disk-all check.
define mon::service::disk (
  String $service_name                                                            = "disk ${title}",
  Optional[String] $display_name                                                  = undef,

  Optional[Variant[Integer,Pattern[/\A[0-9]+%\z/]]] $wfree                        = undef,
  Optional[Variant[Integer,Pattern[/\A[0-9]+%\z/]]] $cfree                        = undef,

  Optional[Variant[Stdlib::Absolutepath,Array[Stdlib::Absolutepath]]] $partitions = if $title =~ Stdlib::Absolutepath { $title } else { undef },
  Optional[Variant[String,Array[String]]] $include_type                           = undef,
  Optional[Variant[String,Array[String]]] $ereg_path                              = undef,
  Optional[Variant[String,Array[String]]] $eregi_path                             = undef,

  Optional[Enum['bytes', 'kB', 'MB', 'GB', 'TB']] $units                          = undef,
  Optional[Integer[0,100]] $inode_wfree                                           = if $wfree =~ Pattern[/\A[0-9]+%\z/] { Integer($wfree.regsubst('%','')) } else { undef },
  Optional[Integer[0,100]] $inode_cfree                                           = if $cfree =~ Pattern[/\A[0-9]+%\z/] { Integer($cfree.regsubst('%','')) } else { undef },

  Boolean $ignore_in_disk_all                                                     = true,
  Boolean $errors_only =
    $include_type !~ Undef or $ereg_path !~ Undef or $eregi_path != Undef or Array($partitions, true).delete_undef_values().length() != 1,
) {
  $num_defined_filters = [$title, $include_type, $ereg_path, $eregi_path].delete_undef_values().length()
  if $num_defined_filters == 0 {
    fail('Need to specify a partition(mountpoint), a type, or an (i)regex for a path.')
  } elsif $num_defined_filters == 1 and $ignore_in_disk_all {

    $_ignore_hash = {
      'partitions' => Array($partitions  , true).delete_undef_values(),
      'type'       => Array($include_type, true).delete_undef_values(),
      'ereg_path'  => Array($ereg_path   , true).delete_undef_values(),
      'eregi_path' => Array($eregi_path  , true).delete_undef_values(),
    }.filter |$key, $val| {
      ! $val.empty()
    }

    mon::misc::add_info_fact { "mon::service::disk/${title}":
      data => {
        'disk_all' => {
          'ignore' => $_ignore_hash,
        },
      },
    }
  }

  mon::service { "disk/${title}" :
    service_name => $service_name,
    display_name => $display_name,
    vars         => {
      cfree       => $cfree,
      ereg_path   => $ereg_path,
      eregi_path  => $eregi_path,
      errors_only => true,
      exact_match => true,
      inode_cfree => $inode_cfree,
      inode_wfree => $inode_wfree,
      partitions  => $partitions,
      units       => $units,
      wfree       => $wfree,
    }
  }
}
