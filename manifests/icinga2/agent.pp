# Configure icinga2 agent
#
class mon::icinga2::agent (
) {
  assert_private()
  if ! defined(Class['mon']) {
    fail('You must include the mon base class first.')
  }

  class { 'icinga2':
    confd    => false,
    features => ['checker','mainlog'],
  }
  class { 'icinga2::feature::api':
    accept_config   => true,
    accept_commands => true,
    pki             => 'icinga2',
    ca_host         => $mon::icinga2_masters[0],
    ticket_salt     => $mon::icinga2_ssl_ticket_salt,
    fingerprint     => $mon::icinga2_icinga_ca_host_fingerprint,
    endpoints       => {},
    zones           => {},
  }
}
