# Topology và môi trường lab

Theo đề (trang 1–3): ba Ubuntu Server 24.04 LTS VM (22.04 cũng được), mỗi VM 2 vCPU và 2 GB RAM, hai NIC: NAT để cài gói và host-only 192.168.56.0/24 để làm underlay. Có thể dùng VMware hoặc VirtualBox; xác định NIC thật bằng `ip -br a`.

| Node | Underlay IP | Vai trò |
|---|---|---|
| central | 192.168.56.10 | NB/SB DB, ovn-northd, ovn-controller, gateway chassis, br-ex |
| host1 | 192.168.56.11 | ovn-controller, vm1, vm3 |
| host2 | 192.168.56.12 | ovn-controller, vm2, vm4 |

| Namespace | Host | Switch | MAC | IP |
|---|---|---|---|---|
| vm1 | host1 | ls1 | 00:00:00:00:01:10 | 10.0.1.10/24 |
| vm2 | host2 | ls1 | 00:00:00:00:01:20 | 10.0.1.20/24 |
| vm3 | host1 | ls2 | 00:00:00:00:02:10 | 10.0.2.10/24 |
| vm4 | host2 | ls2 | 00:00:00:00:02:20 | 10.0.2.20/24 (DHCP) |

```mermaid
graph TD
    OUT[Outside br-ex: 172.16.0.1] --- PUB[public: 172.16.0.0/24]
    PUB --- LR[lr1: gateway 172.16.0.100 on central]
    LR ---|10.0.1.1| LS1[ls1: 10.0.1.0/24]
    LR ---|10.0.2.1| LS2[ls2: 10.0.2.0/24]
    LS1 --- V1[vm1 on host1]
    LS1 --- V2[vm2 on host2]
    LS2 --- V3[vm3 on host1]
    LS2 --- V4[vm4 on host2]
```

- SNAT: `10.0.0.0/16` → `172.16.0.100` (đối với lưu lượng đi ra phù hợp).
- Floating IP DNAT/SNAT: `172.16.0.110` ↔ `10.0.1.10`.
- VIP `10.0.100.100:80` → `10.0.1.10:80,10.0.1.20:80`.
- NB/SB DB TCP 6641/6642; Geneve UDP 6081; workload MTU 1400.

`vm1`–`vm4` là Linux network namespace, không phải VM Ubuntu bổ sung. Các lệnh `ovn-nbctl`, `ovn-sbctl` thực hiện trên `central`. Mạng host-only trên hai máy vật lý riêng biệt không tự liên thông: ưu tiên mỗi thành viên có đầy đủ 3 VM, hoặc thống nhất một lab chung. Không chạy hai script thay đổi cấu hình đồng thời trên lab chung nếu chưa phối hợp.
