# Daily Cup - Sprint 3

10 bảng: 7 bảng cũ + `orders`, `order_items`, `order_item_toppings`.

## Chạy
1. SSMS: chạy `SQL/schema.sql` (XÓA và tạo lại DB), rồi `SQL/seed.sql`.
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
