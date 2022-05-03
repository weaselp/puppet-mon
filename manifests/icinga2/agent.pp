# Configure icinga2 agent
#
class mon::icinga2::agent (
) {
  assert_private()
  assert_type(Boolean, $mon::icinga2::is_master)

  class { 'icinga2':
    confd    => false,
    features => ['checker','mainlog'],
  }
  class { 'icinga2::feature::api':
    accept_config   => true,
    accept_commands => true,
    pki             => 'icinga2',
    ca_host         => $mon::icinga2::icinga2_masters[0],
    ticket_salt     => $mon::icinga2::ssl_ticket_salt,
    fingerprint     => $mon::icinga2::icinga_ca_host_fingerprint,
    endpoints       => {},
    zones           => {},
  }
}
