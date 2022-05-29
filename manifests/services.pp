# Monitor basic services on our hosts.
class mon::services (
) {
  mon::icinga2::object::host { $trusted['certname']: }

  include mon::service::disk_all
  include mon::service::ping

  mon::service { 'icinga': }
  mon::service { 'load': }
  mon::service { 'procs': }
  mon::service { 'ssh': }
  mon::service { 'swap': }
  mon::service { 'users': }
}
