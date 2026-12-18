# Migration from P3TERX

1. Inspect active RPC tasks and wait for or pause transfers. Back up the entire configuration directory with restrictive permissions.
2. Preserve existing config and session files, RPC secret, volume mappings and host port bindings. Review on-download hooks: P3TERX helper scripts are not bundled. Do not mount the same writable session in two running instances.
3. Test the new image with a separate copy of the configuration and an isolated port. Check TLS, DNS, RPC and file integrity.
4. Stop the old service, switch its image, recreate and verify. Keep the old image and backup for rollback.
5. Roll back by restoring the original compose file and configuration if verification fails.
