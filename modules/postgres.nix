{ config, lib, ... }:

let
  cfg = config.services.postgresql;
in
{
  options.services.postgresql.passwordFiles = lib.mkOption {
    type = lib.types.attrsOf lib.types.str;
    default = { };
    description = "PostgreSQL role password files.";
  };

  config = lib.mkIf (cfg.enable && cfg.passwordFiles != { }) {
    systemd.services.postgresql-setup.postStart = lib.concatStringsSep "\n" (
      lib.mapAttrsToList (user: file: ''
        DB_PASSWORD="$(cat ${lib.escapeShellArg file})"
        export DB_PASSWORD

        psql -X -d postgres -v ON_ERROR_STOP=1 \
          -v role=${lib.escapeShellArg user} <<'SQL'
        \getenv password DB_PASSWORD
        ALTER ROLE :"role" PASSWORD :'password';
        SQL

        unset DB_PASSWORD
      '') cfg.passwordFiles
    );
  };
}
