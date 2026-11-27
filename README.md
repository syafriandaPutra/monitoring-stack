# monitoring-stack

Prometheus + Alertmanager + Grafana + node_exporter untuk lab (Ceph cephadm / OpenStack), dipasang ulang dengan satu perintah setiap VM lab baru.

## Isi

| Komponen | Port | Keterangan |
|---|---|---|
| Grafana | 3030 | login `admin` / `student`, dashboard ter-provision otomatis |
| Prometheus | 9090 | target dibuat dari `inventory.ini` |
| Alertmanager | 9193 | default hanya tampil di UI |
| node_exporter | 9100 | dipasang di semua host, dilewati bila port 9100 sudah dipakai (mis. cephadm) |
| Ceph mgr prometheus | 9283 | diaktifkan otomatis (`ceph mgr module enable prometheus`) |

Port sengaja dibedakan dari monitoring bawaan cephadm (Grafana 3000, Prometheus 9095, Alertmanager 9093), jadi keduanya bisa jalan berdampingan. Ubah di `group_vars/all.yml` bila perlu.

Dashboard: **Lab Overview** (bawaan, jalan tanpa internet), plus dari grafana.com saat deploy: Node Exporter Full (1860), Ceph Cluster (2842), Ceph OSD (5336), Ceph Pools (5342).

## Pakai (setiap lab baru)

Dijalankan di **VM monitor** (mis. ceph1), sebagai user `student`:

```bash
# 1. Ambil repo
git clone https://github.com/<user-github>/monitoring-stack.git
cd monitoring-stack

# 2. Isi IP VM lab baru (satu-satunya file yang diubah)
nano inventory.ini

# 3. Deploy (otomatis pasang ansible + sshpass bila belum ada)
bash deploy.sh
```

## Verifikasi

```bash
# Di VM monitor: semua container Up
sudo docker ps --filter name=ms-

# Target Prometheus (node = up; ceph = 1 mgr aktif up, standby boleh down)
curl -s localhost:9090/api/v1/targets | grep -o '"health":"[a-z]*"' | sort | uniq -c
```

Buka di browser: `http://<IP-monitor>:3030` (dashboard Lab Overview) dan `http://<IP-monitor>:9090/targets`.

## Rollback / cleanup

```bash
# Di VM monitor, dari folder repo: hapus container, volume, /opt/monitoring-stack,
# dan node_exporter yang dipasang oleh stack ini (yang bawaan cephadm tidak disentuh)
bash deploy.sh cleanup
```

Module Ceph `prometheus` tidak dimatikan (umumnya sudah aktif bawaan cephadm). Bila perlu: `sudo cephadm shell -- ceph mgr module disable prometheus`.

## Struktur

```
inventory.ini              # IP host: [monitor] [ceph] [openstack] [extra]
group_vars/all.yml         # user/password lab, port, versi, daftar dashboard
site.yml / cleanup.yml     # playbook deploy & rollback
deploy.sh                  # pembungkus satu klik
templates/prometheus.yml.j2
files/                     # docker-compose.yml, alerts, alertmanager, provisioning Grafana
```

## Catatan

- Password lab `student` ada di `group_vars/all.yml`. Hanya untuk lab, jangan dipakai di lingkungan lain.
- Tanpa internet di VM: dashboard grafana.com dilewati, Lab Overview tetap ada. Image Docker tetap perlu diunduh.
- Alert: InstanceDown, HighCpu, LowMemory, DiskAlmostFull, CephExporterDown, CephHealthWarn/Error, CephOsdDown.
