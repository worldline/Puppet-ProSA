# @summary
#   Guides the basic setup and installation of ProSA on your system.
#
# A description of what this class does
#
# @example
#   class { 'prosa': }
#
# @param prosa_name
#   The name of your ProSA. It take this name to advertise himself.
#   This name is sometime very important for some processors.
#
# @param service_name
#   Sets the name of the ProSA service.
#
# @param bin_repo
#   Link to the binary repository where the ProSA binary can be find.
#   See [Puppet File source attribute](https://www.puppet.com/docs/puppet/8/types/file.html#file-attribute-source) to set this parameter
#
# @param bin_path
#   Sets the path where the ProSA binary will be located.
#
# @param monitor_path
#   Sets the path where the ProSA monitoring script will be located.
#
# @param log_dir
#   Sets the directory where the ProSA logs files are located.
#
# @param conf_dir
#   Sets the directory where the ProSA configuration files are located.
#
# @param service_enable
#   Determines whether Puppet enables the ProSA service when the system is booted.
#
# @param service_manage
#   Determines whether Puppet manages the ProSA service's state.
#
# @param service_ensure
#   Determines whether Puppet should make sure the service is running. 
#   Valid values are: `true` (or `running`) or `false` (or `stopped`).<br />
#   The `false` or `stopped` values set the ProSA service resource's `ensure` parameter 
#   to `false`, which is useful when you want to let the service be managed by another 
#   application.<br />
#
# @param service_limit_nofile
#   Sets the limit on the number of open file descriptors for the ProSA service.<br />
#   This parameter corresponds to the `LimitNOFILE` directive in the systemd service unit file.<br />
#   Apply the default system limit when set to `undef`.
#
# @param service_timezone
#   Sets the `TZ` environment variable of the ProSA service, used by adaptors to convert local dates.<br />
#   Accepts a timezone name (`Europe/Paris`) or a POSIX TZ string (`CET-1CEST-2,M3.5.0/02:00:00,M10.5.0/03:00:00`).<br />
#   Apply the system timezone when set to `undef`.
#
# @param config_auto_reload
#   Determines whether ProSA reloads its processor configuration files by itself.<br />
#   When `true`, changes of processor and adaptor configuration files (see `prosa::proc`) don't restart the ProSA service.
#   The main configuration file, the binary, the service unit and a new processor always restart it.<br />
#   When `false`, the ProSA service restarts on every configuration change.<br />
#   Requires a ProSA built with ProSA 0.5 or later, older versions never reload their configuration.<br />
#   When `service_manage` is `true`, changing this value restarts the ProSA service once.
#
# @param manage_user
#   When `false`, stops Puppet from creating the user resource.<br />
#   This is for instances when you have a user, created from another Puppet module, you want 
#   to use to run ProSA. Without this parameter, attempting to use a previously established 
#   user would result in a duplicate resource error.
#
# @param manage_group
#   When `false`, stops Puppet from creating the group resource.<br />
#   If you have a group created from another Puppet module that you want to use to run ProSA, 
#   set this to `false`. Without this parameter, attempting to use a previously established 
#   group results in a duplicate resource error.
#
# @param user
#   Change the user that ProSA uses to run.
#   To prevent Puppet from managing the user, set the `manage_user` parameter to `false`.
#
# @param group
#   Changes the group ID that ProSA uses to run.
#   To prevent Puppet from managing the user, set the `manage_user` parameter to `false`.
#
# @param telemetry_level
#   Configures the ProSA [TelemetryLevel](https://docs.rs/prosa-utils/latest/prosa_utils/config/tracing/enum.TelemetryLevel.html) directive
#   which adjusts the verbosity of telemetry messages recorded.
#
# @param telemetry_attributes
#   Configures the ProSA [Telemetry Attributes](https://docs.rs/prosa-utils/latest/prosa_utils/config/observability/struct.Observability.html) directive
#   which allows to add custom attributes to telemetry messages.<br />
#   Refer to the [ProSA book](https://worldline.github.io/ProSA/ch01-02-01-observability.html) for more details on how to configure this directive.
#
# @example Setting custom telemetry attributes
#   class { 'prosa':
#     telemetry_attributes => {
#       'service.name' => 'prosa-service',
#       'host.id'      => 'fdbf79e8af94cb7f9e8df36789187052',
#     }
#   }
#
# @param observability
#   Configures the ProSA [Observability](https://docs.rs/prosa-utils/latest/prosa_utils/config/observability/struct.Observability.html) directive
#   which configure metrics, traces and logs export.<br />
#   The `endpoint` key is the shared HTTP endpoint serving Prometheus metrics and health probes.
#   It must be an `address:port`, like `0.0.0.0:9090`.<br />
#   The legacy `metrics.prometheus.endpoint` key is still accepted for ProSA older than 0.5.2.<br />
#   Refer to the [ProSA book](https://worldline.github.io/ProSA/ch01-02-01-observability.html) for more details on how to configure this directive.
#
# @example Setting custom observability configuration
#   class { 'prosa':
#     observability => {
#       'endpoint' => '0.0.0.0:9090',
#       'metrics'  => {
#         'stdout' => {
#           'level' => 'info',
#         },
#       },
#       'traces'   => {
#         'stdout' => {
#           'level' => 'info',
#         },
#       },
#       'logs'     => {
#         'stdout' => {
#           'level' => 'info',
#         },
#       },
#     }
#   }
#
class prosa (
  String $prosa_name                                              = $prosa::params::prosa_name,
  String $service_name                                            = $prosa::params::service_name,
  Optional[String] $bin_repo                                      = undef,
  Stdlib::Absolutepath $bin_path                                  = $prosa::params::bin_path,
  Stdlib::Absolutepath $monitor_path                              = $prosa::params::monitor_path,
  Stdlib::Absolutepath $log_dir                                   = '/var/log',
  Stdlib::Absolutepath $conf_dir                                  = $prosa::params::conf_dir,
  Boolean $service_enable                                         = true,
  Boolean $service_manage                                         = true,
  Variant[Stdlib::Ensure::Service, Boolean] $service_ensure       = 'running',
  Optional[Integer] $service_limit_nofile                         = undef,
  Optional[Pattern[/\A[^\s"\\%]+\z/]] $service_timezone           = undef,
  Boolean $config_auto_reload                                     = false,
  Boolean $manage_user                                            = true,
  Boolean $manage_group                                           = true,
  String $user                                                    = $prosa::params::user,
  String $group                                                   = $prosa::params::group,
  ProSA::TelemetryLevel $telemetry_level                          = $prosa::params::telemetry_level,
  Optional[Hash[String, String]] $telemetry_attributes            = undef,
  ProSA::Observability $observability                             = $prosa::params::observability,
) inherits prosa::params {
  # Restart ProSA on processor configuration change only if it doesn't reload it by itself
  $config_notify = $config_auto_reload ? {
    true    => undef,
    default => Class['prosa::service'],
  }

  # declare ProSA user and group
  if $manage_group {
    group { $group:
      ensure => present,
    }
  }
  if $manage_user {
    user { $user:
      ensure  => present,
      comment => 'ProSA user',
      gid     => $group,
    }
  }

  # Ensure configuration folder exist
  file { $conf_dir:
    ensure => directory,
    owner  => $user,
    group  => $group,
    mode   => '0755',
  }

  # Create ProSA main configuration file
  file { "${conf_dir}/prosa.yml":
    ensure  => file,
    owner   => $user,
    group   => $group,
    mode    => '0644',
    content => epp('prosa/prosa.yml.epp', {
        'prosa_name'           => $prosa_name,
        'telemetry_level'      => $telemetry_level,
        'telemetry_attributes' => $telemetry_attributes,
        'observability'        => $observability,
    }),
    require => File[$conf_dir],
    notify  => Class['prosa::service'],
  }

  # Create a ProSA monitoring script only if the metrics endpoint is locally configure
  # The shared `endpoint` is the current one, `metrics.prometheus.endpoint` is the legacy one
  $prometheus_endpoint = $observability['endpoint'] ? {
    undef   => $observability.dig('metrics', 'prometheus', 'endpoint'),
    default => $observability['endpoint'],
  }

  if $prometheus_endpoint {
    $prometheus_port_string = $prometheus_endpoint ? {
      /:([0-9]+)$/ => regsubst($prometheus_endpoint, '^.*:([0-9]+)$', '\1'),
      default      => fail("Invalid ProSA Prometheus endpoint '${prometheus_endpoint}': expected an address ending with :port"),
    }
    $prometheus_port = Integer($prometheus_port_string)

    if $prometheus_port < 1 or $prometheus_port > 65535 {
      fail("Invalid ProSA Prometheus port '${prometheus_port}' extracted from endpoint '${prometheus_endpoint}'")
    }

    file { $monitor_path:
      ensure  => file,
      owner   => 'root',
      group   => $prosa::params::root_group,
      mode    => '0755',
      content => epp('prosa/prosa-monitor.py.epp', {
          'metrics_url' => "http://127.0.0.1:${prometheus_port}/metrics",
      }),
    }
  }

  # Download ProSA binary from an external binary repository
  if $bin_repo {
    file { $bin_path:
      ensure => file,
      owner  => 'root',
      group  => $prosa::params::root_group,
      mode   => '0755',
      source => $bin_repo,
      notify => Class['prosa::service'],
    }
  }

  # Declare ProSA service
  class { 'prosa::service':
    prosa_name           => $prosa_name,
    service_name         => $service_name,
    service_binary       => $bin_path,
    app_conf             => $conf_dir,
    user                 => $user,
    group                => $group,
    service_enable       => $service_enable,
    service_ensure       => $service_ensure,
    service_manage       => $service_manage,
    service_limit_nofile => $service_limit_nofile,
    service_timezone     => $service_timezone,
    config_auto_reload   => $config_auto_reload,
  }
}
