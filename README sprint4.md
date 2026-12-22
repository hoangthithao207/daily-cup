# Daily Cup - Sprint 3 và 4

10 bảng: 7 bảng cũ + `orders`, `order_items`, `order_item_toppings`.

## Chạy
1. SSMS: chạy `SQL/schema.sql` (XÓA và tạo lại DB), rồi `SQL/seed.sql`, `SQL/permissions.sql` (đổi mật khẩu trong file trước).
2. `cd api`, `npm install`, chép `.env.example` thành `.env`, điền tài khoản SQL Server, `npm start`.
   Cần bật SQL Server Authentication và TCP/IP.

## API (header `X-User-Id: 2`)
| Phương thức | Đường dẫn | Chức năng |
|---|---|---|
| POST | /api/orders | Đặt đơn từ giỏ. Body: `{"receiveMethod":"delivery","address":"..."}` |
| PATCH | /api/orders/:id/cancel | Hủy đơn `pending` |
| GET | /api/orders | Lịch sử đơn |
| GET | /api/orders/:id | Chi tiết đơn |

`X-User-Id` chỉ để demo, ai cũng giả được: phải thay bằng đăng nhập thật.

## ERD phần mới
```mermaid
erDiagram
    users ||--o{ orders : dat
    orders ||--|{ order_items : gom
    drinks ||--o{ order_items : duoc_dat
    sizes ||--o{ order_items : co
    order_items ||--o{ order_item_toppings : kem
    toppings ||--o{ order_item_toppings : duoc_them
```

## Sprint 4: API admin (header `X-User-Id: 1`)
| Phương thức | Đường dẫn | Chức năng |
|---|---|---|
| GET, POST | /api/admin/drinks | Xem, thêm đồ uống |
| PATCH | /api/admin/drinks/:id | Sửa giá, tên, trạng thái (`hidden` thay cho xóa) |
| GET | /api/admin/orders?status=pending | Xem đơn |
| PATCH | /api/admin/orders/:id/status | Đổi trạng thái, body `{"status":"preparing"}` |

Phân quyền: API kiểm tra `users.role`; CSDL giới hạn quyền của login `dc_api_login` (`SQL/permissions.sql`).
