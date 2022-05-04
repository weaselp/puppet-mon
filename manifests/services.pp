# Monitor basic services on our hosts.
class mon::services (
) {
  mon::icinga2::object::host { $trusted['certname']: }

  mon::icinga2::object::service { 'disk': }
  mon::icinga2::object::service { 'icinga': }
  mon::icinga2::object::service { 'load': }
  mon::icinga2::object::service { 'swap': }
  mon::icinga2::object::service { 'users': }

  #mon::icinga2::object::service { 'ping4': }

  mon::check::procs { $trusted['certname']: }
  mon::check::ssh { $trusted['certname']: }
  mon::check::ping6 { $trusted['certname']: }
}
