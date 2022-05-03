# Monitor basic services on our hosts.
class mon::services (
) {
  mon::icinga2::object::host { $trusted['certname']: }

  mon::icinga2::object::service { 'disk': }
  mon::icinga2::object::service { 'icinga': }
  mon::icinga2::object::service { 'load': }
  mon::icinga2::object::service { 'procs': }
  mon::icinga2::object::service { 'swap': }
  mon::icinga2::object::service { 'users': }

  #mon::icinga2::object::service { 'ping4': }
  mon::icinga2::object::service { 'ping6': local => false }
  mon::icinga2::object::service { 'ssh': local => false }
}
