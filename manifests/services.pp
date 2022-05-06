# Monitor basic services on our hosts.
class mon::services (
) {
  mon::icinga2::object::host { $trusted['certname']: }

  mon::icinga2::object::service { 'icinga': }

  #mon::icinga2::object::service { 'ping4': }

  include mon::service::disk
  include mon::service::load
  include mon::service::ping6
  include mon::service::procs
  include mon::service::ssh
  include mon::service::swap
  include mon::service::users
}
