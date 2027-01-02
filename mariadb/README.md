# MariaDB Helm Chart

A Helm chart for deploying a MariaDB instance using the [mariadb-operator](https://github.com/mariadb-operator/mariadb-operator).

This chart provides a highly configurable way to deploy MariaDB on Kubernetes, with support for replication, backups, metrics, and automatic database/user creation.

## Prerequisites

* Kubernetes 1.19+
* Helm 3.2+
* The [mariadb-operator](https://github.com/mariadb-operator/mariadb-operator) must be installed in your cluster.

## Installing the Chart

To install the chart with the release name `my-release`:

```bash
helm install my-release .
```

## Uninstalling the Chart

To uninstall/delete the `my-release` deployment:

```bash
helm uninstall my-release
```

## Configuration

The following table lists the configurable parameters of the MariaDB chart and their default values.

| Parameter | Description | Default |
| --- | --- | --- |
| `imagePullSecrets` | Global imagePullSecrets for all components. These are used if component-specific `imagePullSecrets` are not provided. | `[]` |
| `architecture` | MariaDB architecture. Allowed values: `standalone` or `replication`. | `standalone` |
| `replicas` | Number of replicas (used when architecture is replication). | `2` |
| `image.registry` | Global Docker image registry. | `docker.io` |
| `image.repository` | The image repository to use for the MariaDB instance. | `mariadb` |
| `image.tag` | The image tag to use. | `"10.6"` |
| `image.pullPolicy` | The image pull policy. | `IfNotPresent` |
| `image.pullSecrets` | imagePullSecrets for the main MariaDB image. Overrides global `imagePullSecrets`. | `[]` |
| `autoUpgrade` | Run `mariadb-upgrade` when a pod starts, so the system tables follow a new major version. Set it in the same change as `image.tag`, after a backup (no downgrade is possible), and leave it on. Changing it restarts the database pods. Needs mariadb-operator 26.10+. | `false` |
| `auth.database` | Database to be created on startup. | `""` |
| `auth.username` | User to be created on startup. | `""` |
| `auth.maxUserConnections` | Maximum number of simultaneous connections allowed per user. | `50` |
| `myCnf` | Custom MariaDB configuration (my.cnf). | `[mariadb]\nbind-address=0.0.0.0\ndefault_storage_engine=InnoDB\nbinlog_format=row\ninnodb_autoinc_lock_mode=2\nmax_allowed_packet=256M` |
| `resources.limits.cpu` | CPU limits for the MariaDB container. | `500m` |
| `resources.limits.memory` | Memory limits for the MariaDB container. | `1Gi` |
| `resources.requests.cpu` | CPU requests for the MariaDB container. | `200m` |
| `resources.requests.memory` | Memory requests for the MariaDB container. | `256Mi` |
| `persistence.size` | The size of the persistent volume. | `10Gi` |
| `persistence.storageClassName` | Storage class name for the persistent volume. | `""` |
| `persistence.ephemeral` | Use ephemeral storage instead of a persistent volume. | `false` |
| `nodeSelector` | Pin MariaDB pods (primary + replicas) to nodes matching these labels. Maps directly to `MariaDB.spec.nodeSelector`. | `{}` |
| `tolerations` | Tolerate node taints so MariaDB pods can land on dedicated/tainted node pools. Maps directly to `MariaDB.spec.tolerations`. | `[]` |
| `podAntiAffinity` | Keep the primary and each replica on different nodes (required anti-affinity on `app.kubernetes.io/instance` over `kubernetes.io/hostname`). Unlike the operator's `affinity.antiAffinityEnabled` (which its webhook won't let change once an affinity block exists), it can be turned on and off again; changing it rolls the pods with a primary switchover. Needs at least `replicas` schedulable nodes. | `false` |
| `service.type` | Kubernetes Service type for the common service. | `ClusterIP` |
| `service.annotations` | Annotations for the common service. | `{}` |
| `primary.containerPorts.mysql` | The port to expose MariaDB on. | `3306` |
| `primary.automaticFailover` | Enable automatic failover for primary. | `true` |
| `primary.automaticFailoverDelay` | Add a delay before triggering the failover operation to avoid failovers due to transient issues. Note that the delay should be lower than the readiness probe failure threshold (e.g. 20 seconds delay when readiness threshold is 30 seconds). | `5s` |
| `primary.service.type` | Kubernetes Service type for the primary instance. | `ClusterIP` |
| `primary.service.annotations` | Annotations for the primary service. | `{}` |
| `secondary.enabled` | Enable secondary replicas. | `false` |
| `secondary.service.type` | Kubernetes Service type for secondary instances. | `ClusterIP` |
| `secondary.service.annotations` | Annotations for the secondary service. | `{}` |
| `secondary.semiSync.enabled` | Enable semi-synchronous replication. | `true` |
| `secondary.replica.recovery.enabled` | Enable replica recovery. | `false` |
| `secondary.replica.recovery.errorDurationThreshold` | Threshold duration of errors before recovery is triggered. | `5m` |
| `backup.enabled` | Enable or disable backups. | `false` |
| `backup.type` | Backup type. Allowed values: `logical` or `physical`. | `logical` |
| `backup.waitForIt` | Whether the backup should wait for MariaDB to be ready. | `true` |
| `backup.databases` | List of databases to backup. Default backup all databases. | `[]` |
| `backup.schedule` | The cron schedule for backups. | `"0 0 * * *"` |
| `backup.timezone` | Timezone for the backup schedule. | `"America/Vancouver"` |
| `backup.tolerations` | Tolerate node taints on backup pods. Backup pods are typically co-located with MariaDB primaries/replicas (`physical.podAffinity: true`), so they need the same tolerations as the DB pods. Maps to `Backup.spec.tolerations` / `PhysicalBackup.spec.tolerations`. | `[]` |
| `backup.physical.immediate` | Whether the physical backup should be taken immediately on first reconcile. Default `false` because a fresh install has no data yet, and a brownfield install seeded via `bootstrapFrom` would otherwise capture a mid-restore snapshot. Set to `true` only if you explicitly want a first-reconcile backup. | `false` |
| `backup.physical.target` | The MariaDB instance to backup (e.g., `Replica` or `PreferReplica`). | `Replica` |
| `backup.physical.timeout` | Timeout for the physical backup to complete. | `1h` |
| `backup.physical.podAffinity` | Whether the physical backup pod should be scheduled on the same node as the MariaDB instance. | `true` |
| `backup.compression` | Compression algorithm for backups. | `bzip2` |
| `backup.storage` | Configuration for backup storage (PVC, NFS, S3). For physical backups, only S3 and VolumnSnapshot are supported| `{}` |
| `backup.imagePullSecrets` | imagePullSecrets for the backup job. Overrides global `imagePullSecrets`. | `[]` |
| `backup.stagingStorage.enabled` | Enable staging storage (required for S3). | `false` |
| `backup.stagingStorage.persistentVolumeClaim` | PVC configuration for staging storage. | `{}` |
| `backup.args` | Arguments to pass to the backup command. | `[]` |
| `backup.retention` | Retention policy for backups. | `720h` |
| `backup.logLevel` | Log level for the backup job. | `info` |
| `backup.resources` | Resource requests and limits for the backup job. | `{requests: {cpu: 100m, memory: 128Mi}, limits: {cpu: 300m, memory: 512Mi}}` |
| `bootstrapFrom` | Configuration to bootstrap new MariaDB instances from existing backups/sources. This section is only rendered if specific bootstrap fields are configured (excluding `imagePullSecrets`). | `{}` |
| `bootstrapFrom.imagePullSecrets` | imagePullSecrets for the bootstrap job. Overrides global `imagePullSecrets`. | `[]` |
| `restore.enabled` | Enable or disable restore. | `false` |
| `restore.backupName` | The name of the backup to restore from. | `""` |
| `restore.imagePullSecrets` | imagePullSecrets for the restore job. Overrides global `imagePullSecrets`. | `[]` |
| `metrics.enabled` | Enable or disable metrics. | `false` |
| `metrics.exporter.image` | The image for the metrics exporter. | `prom/mysqld-exporter:v0.18.0` |
| `metrics.exporter.imagePullPolicy` | The image pull policy for the metrics exporter. | `IfNotPresent` |
| `metrics.exporter.imagePullSecrets` | Image pull secrets for the metrics exporter. Overrides global `imagePullSecrets`. | `[]` |
| `metrics.exporter.resources` | Resources for the metrics exporter. | `{}` |
| `metrics.serviceMonitor.jobLabel` | Job label for the ServiceMonitor. | `""` |
| `metrics.serviceMonitor.interval` | The scrape interval for the ServiceMonitor. | `30s` |
| `metrics.serviceMonitor.scrapeTimeout` | The scrape timeout for the ServiceMonitor. | `10s` |
| `metrics.username` | Username of the monitoring user. | `""` |
| `metrics.passwordSecretKeyRef` | Reference to the password secret for the monitoring user. | `{}` |
| `encryption.enabled` | Whether NEW writes get encrypted. See [Encryption](#encryption) before setting this to `false` on a release that's had it `true` before. | `false` |
| `encryption.forceProvision` | Keeps the plugin/key/config provisioned even when `enabled` is `false`. Must be set manually — see [Encryption](#encryption). | `false` |
| `encryption.keyId` | The `key_id` (from the key manifest) new writes get encrypted under. Bump this after rotating — see [Generating the key pair](#generating-the-key-pair). | `1` |
| `encryption.keysPath` | Directory the keys Secret is mounted into inside the container. | `/etc/mysql/encryption-keys` |
| `encryption.encryptionKeysFile` | Filename (under `keysPath`) for the openssl-encrypted key manifest. | `keyfile.enc` |
| `encryption.keyFile` | Filename (under `keysPath`) for the raw file key that decrypts `encryptionKeysFile`. | `keyfile.key` |
| `encryption.confPath` | Directory the generated `encryption.cnf` is mounted into | `/etc/mysql/encryption-conf` |
| `encryption.confFile` | Filename (under `confPath`) for the generated encryption plugin config. | `encryption.cnf` |
| `encryption.vaultKeysPath` | Base Vault path; the actual secret is looked up at `<vaultKeysPath>/<release fullname>`, so every release reads its own key. | `mariadb-operator/encryption` |
| `encryption.vaultKeyKeysFile` | Vault property holding the base64 of the encrypted key manifest | `keyfile_b64` |
| `encryption.vaultKeyFileKey` | Vault property holding the raw file key | `filekey` |

## Encryption

MariaDB data-at-rest encryption (TDE) via the `file_key_management` plugin.

### Vault

The chart looks up a Vault secret at `<encryption.vaultKeysPath>/<release fullname>` (e.g. `mariadb-operator/encryption/hotcrp-mariadb`), and is expected to hold two values:

| Property (Vault) | Maps to | Content |
| --- | --- | --- |
| `keyfile_b64` | `encryption.encryptionKeysFile` (`keyfile.enc`) | **Base64** encoded version of the openssl-encrypted key manifest, not the raw binary. The `ExternalSecret` base64-*decodes* this before creating the Kubernetes Secret. |
| `filekey` | `encryption.keyFile` (`keyfile.key`) | The raw file key, stored **as-is** — no base64. This is used verbatim as the password that decrypts `keyfile.enc`. |


### Generating the key pair

The key manifest holds one or more `<key_id>;<hex-key>` lines and is itself encrypted at rest with a separate file key, per [MariaDB's file_key_management docs](https://mariadb.com/docs/server/security/encryption/data-at-rest-encryption/key-management-and-encryption-plugins/file-key-management-encryption-plugin).

Run [`scripts/generate-encryption-keys.sh`](./scripts/generate-encryption-keys.sh) to generate a fresh key pair for a new release:

```bash
./scripts/generate-encryption-keys.sh
```

This writes `keyfile.enc`, `keyfile.enc.b64` (already base64-encoded), and `keyfile.key` to the current directory, and prints exactly what to write into Vault at `mariadb-operator/encryption/<release fullname>` (`keyfile_b64` / `filekey`). The plaintext manifest only ever exists as a temp file, which gets deleted once it's encrypted. Add `--keep-manifest` if you want to inspect it as `keyfile.txt` before pushing to Vault, then discard it yourself once done.

**Rotating an existing key pair?** Use `--rotate` instead of generating fresh — this appends a new `key_id` to the existing manifest rather than replacing it. Anything ever encrypted under an older `key_id` — tables still on that key, older backups, anything — needs that `key_id` to still be in the manifest to stay readable. Dropping an old `key_id` makes whatever it protected permanently unrecoverable, so `--rotate` only ever adds, never removes:

```bash
./scripts/generate-encryption-keys.sh --rotate <existing-keyfile.enc> <existing-keyfile.key>
```

`--rotate` regenerates the file key too, so `keyfile_b64` and `filekey` must be updated together in Vault — they're both properties of the same secret, so a single write covers it, just don't push one without the other.

#### What rotation does — and doesn't do

This chart runs MariaDB 10.6 Community Server. `file_key_management` on Community does not support key rotation in the Enterprise sense — there's no `FLUSH FILE_KEY_MANAGEMENT_KEYS`, and the plugin only reads the manifest once, at startup. `--rotate` and `encryption.keyId` only ever influence **new writes**:

- Bumping `encryption.keyId` and restarting changes which `key_id` *new* tables get created under. It does **not** touch existing tables — they stay on whatever `key_id` they were created with, indefinitely.
- `innodb_encryption_rotate_key_age`'s background re-encryption only rotates a tablespace to a newer *version* of the same `key_id`; it never moves a tablespace to a different `key_id`.
- The redo log and temporary tablespace are always encrypted under `key_id` 1, regardless of `encryption.keyId`. Practically, `key_id` 1 can never be fully retired.

To move an **existing** table onto the new key, run this per table (rebuilds it, so plan for the I/O and lock time on anything large):

```sql
ALTER TABLE <table> ENCRYPTION_KEY_ID=<new_id>;
```

To apply the new default for future tables, in order:

1. Push the rotated manifest to Vault (`keyfile_b64` and `filekey` together).
2. Confirm the `ExternalSecret` has actually synced — it refreshes hourly by default, so either wait for that or force it — **before** the next step. Restarting while the mounted Secret still has the old manifest points MariaDB at a `key_id` it doesn't have yet.
3. Set `encryption.keyId` to the new value, then restart the pod(s) explicitly. Changing `encryption.keyId` only edits the encryption `ConfigMap`, which the operator doesn't watch (only `myCnf`, Galera config, TLS certs, and the metrics secret trigger its own safe rolling-restart), so nothing restarts on its own. `kubectl rollout restart` is also a no-op here — the StatefulSet uses `OnDelete`, so it only stages a template annotation; nothing actually deletes pods to pick it up.

   Deleting a pod doesn't touch its data — each pod has its own PVC, decoupled from the pod's lifecycle, and Kubernetes recreates the pod against the *same* PVC. The risk below isn't data loss; it's an *unplanned primary/replica role swap* if you delete the wrong pod in a replication setup.
   - `architecture: standalone`: one pod — `kubectl delete pod <fullname>-mariadb-0` is safe, there's nothing to fail over to.
   - `architecture: replication`: **don't delete the primary pod directly.** `autoFailoverDelay` defaults to `0`, so a `NotReady` primary gets a replica promoted almost immediately — that's a real failover, not a like-for-like restart. Restart replica pods first, one at a time, letting each rejoin before moving to the next. Once they're updated, either trigger a manual switchover onto an already-updated replica (`spec.replication.primary.podIndex`) before restarting the original primary, or restart it during a window where a brief real failover is acceptable.

Do not use `SET GLOBAL innodb_default_encryption_key_id` as a way to apply a new key without restarting. The plugin never re-reads the manifest after startup, so on a server that's still running with the old one loaded, this doesn't just fail to help — it makes the *next* `CREATE TABLE` fail outright (`errno: 140`), even once the correct key material is already sitting in the mounted Secret.

Discard `keyfile.txt` (the unencrypted manifest) once `keyfile.enc` is written — only `keyfile.enc` and `keyfile.key` go into vault.

### Rolling Back

Setting `encryption.enabled: false` does not *instantly* decrypt existing data, but it does kick off MariaDB's own background decryption: InnoDB's encryption threads (`innodb_encryption_threads`) walk existing tablespaces and decrypt them once `innodb_encrypt_tables` flips to `OFF`. **That background decryption can't run at all without the plugin and key still in place** — so don't just flip `enabled` to `false`. Set `encryption.forceProvision: true` at the same time (or beforehand); this keeps the plugin, key material, and config provisioned regardless of `enabled`'s value.

`forceProvision` is a manual flag, not inferred automatically — set it to `true` as soon as encryption has ever been turned on for a release, and leave it `true` even after setting `enabled: false`, until you've confirmed decryption has actually finished (query `information_schema.INNODB_TABLESPACES_ENCRYPTION` and check that nothing is still reported as encrypted). Only then is it safe to set `forceProvision: false` and remove the Vault secret or the `<fullname>-encryption-keys` Kubernetes Secret — doing so any earlier leaves tablespaces that are still encrypted and now permanently unreadable.

## Testing
```bash
# standard
helm install --debug mariadb-test .
# replication
helm install --debug mariadb-test --set architecture=replication --set replicas=4 .
# with custom user and database
helm install --debug mariadb-test --set architecture=replication --set replicas=4  --set auth.database=dbtest --set auth.username=dbtest .

# replication with backup enabled
helm install --debug mariadb-test --set architecture=replication --set auth.database=dbtest --set auth.username=dbtest \
  --set backup.enabled=true --set backup.schedule="0 0 * * *" \
  --set backup.storage.volume.nfs.server=nfs.example.com \
  --set backup.storage.volume.nfs.path=\/test \
  .

# replication with physical backup enabled
helm install --debug mariadb-test --set architecture=replication --set auth.database=dbtest --set auth.username=dbtest \
  --set backup.enabled=true --set backup.type=physical --set backup.schedule="0 0 * * *" \
  --set backup.storage.s3.bucket=s3-backup-bucket \
  --set backup.storage.s3.prefix=service-name \
  --set backup.storage.s3.endpoint=s3.amazonaws.com \
  --set backup.storage.s3.region=ca-central-1 \
  --set backup.storage.s3.accessKeyIdSecretKeyRef.name=id-secret-name \
  --set backup.storage.s3.accessKeyIdSecretKeyRef.key=id-secret-key \
  --set backup.storage.s3.secretAccessKeySecretKeyRef.name=key-secret-name \
  --set backup.storage.s3.secretAccessKeySecretKeyRef.key=key-secret-key \
  --set backup.storage.s3.tls.enabled=true
  .

# bootstrap from existing data, the restore file name should follow this format: backup.2024-08-26T12:24:34Z.sql and located in the nfs path
helm install --debug mariadb-test --set architecture=replication --set auth.database=dbtest --set auth.username=dbtest \
  --set bootstrapFrom.volume.nfs.server=storageverf.lthub.ubc.ca \
  --set bootstrapFrom.volume.nfs.path=\/hotcrp-test \
  --set bootstrapFrom.targetRecoveryTime=`date -u +"%Y-%m-%dT%H:%M:%SZ"` \
  --set bootstrapFrom.restoreJob.args\[0\]="dbtest" \
  .

# clean up
helm uninstall mariadb-test
kubectl delete pvc storage-mariadb-test-0 storage-mariadb-test-1
kubectl delete secret mariadb-test-root
```
