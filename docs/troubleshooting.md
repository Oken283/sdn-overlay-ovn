# Troubleshooting

Ghi mỗi sự cố: thời điểm, node, bước, triệu chứng, lệnh kiểm tra, nguyên nhân, cách sửa và kiểm thử lại. Chưa có lỗi thực tế được ghi nhận trong bộ khung.

| Triệu chứng tham khảo từ đề | Lệnh kiểm tra |
|---|---|
| Thiếu chassis | `ovs-vsctl get open . external_ids`, `ss -ltn` trên central |
| Logical port chưa bind | `ovs-vsctl list interface vm1`, kiểm tra iface-id |
| Cùng host được, khác host lỗi | `ovs-vsctl show`, ping IP underlay, kiểm tra encap IP/NIC |
| Ping nhỏ được nhưng lớn lỗi | Kiểm tra MTU workload/underlay |
| NAT/floating IP không hoạt động | `ovn-nbctl lrp-get-gateway-chassis lr1-public`, bridge mapping |
| Traffic bị chặn | `ovn-trace --detailed`, `ovn-nbctl acl-list pg_web`, log ovn-controller |

## Nhật ký thực nghiệm

| ID | Node/bước | Triệu chứng | Nguyên nhân | Cách sửa | Kiểm tra lại |
|---|---|---|---|---|---|
| TBD | | | | | |
