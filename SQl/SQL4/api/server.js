const express = require('express');
const sql = require('mssql');

const app = express();
app.use(express.json());

const db = new sql.ConnectionPool({
  server: process.env.DB_SERVER,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: 'daily_cup',
  options: { trustServerCertificate: true },
});
const connected = db.connect();
const request = async (params) => {
  await connected;
  const r = db.request();
  for (const [k, [type, value]] of Object.entries(params)) r.input(k, type, value);
  return r;
};
const wrap = (fn) => (req, res, next) => fn(req, res).catch(next);
const fail = (res, code, message) => res.status(code).json({ message });
const isId = (v) => /^[1-9]\d{0,8}$/.test(v);

// CHỈ ĐỂ DEMO: thay bằng JWT/session trước khi dùng thật
app.use('/api', (req, res, next) => {
  const id = req.get('X-User-Id') || '';
  if (!isId(id)) return fail(res, 401, 'Chưa đăng nhập');
  req.userId = Number(id);
  next();
});

app.post('/api/orders', wrap(async (req, res) => {
  const { receiveMethod, address } = req.body || {};
  if (!['pickup', 'delivery'].includes(receiveMethod))
    return fail(res, 400, 'receiveMethod phải là pickup hoặc delivery');
  if (address != null && (typeof address !== 'string' || address.length > 255))
    return fail(res, 400, 'Địa chỉ không hợp lệ');
  const r = await request({
    user_id: [sql.Int, req.userId],
    receive_method: [sql.VarChar(10), receiveMethod],
    address: [sql.NVarChar(255), address ?? null],
  });
  const result = await r.execute('usp_place_order');
  res.status(201).json(result.recordset[0]);
}));

app.patch('/api/orders/:id/cancel', wrap(async (req, res) => {
  if (!isId(req.params.id)) return fail(res, 400, 'Mã đơn không hợp lệ');
  const params = { id: [sql.Int, Number(req.params.id)], uid: [sql.Int, req.userId] };
  const upd = await (await request(params)).query(
    "UPDATE orders SET status = 'cancelled' WHERE id = @id AND user_id = @uid AND status = 'pending'");
  if (upd.rowsAffected[0]) return res.json({ id: Number(req.params.id), status: 'cancelled' });
  const found = await (await request(params)).query(
    'SELECT status FROM orders WHERE id = @id AND user_id = @uid');
  if (!found.recordset.length) return fail(res, 404, 'Không tìm thấy đơn');
  fail(res, 409, 'Chỉ hủy được đơn đang chờ xác nhận');
}));

app.get('/api/orders', wrap(async (req, res) => {
  const r = await request({ uid: [sql.Int, req.userId] });
  const result = await r.query(
    `SELECT id, receive_method, total, status, created_at FROM orders
     WHERE user_id = @uid ORDER BY created_at DESC, id DESC`);
  res.json(result.recordset);
}));

app.get('/api/orders/:id', wrap(async (req, res) => {
  if (!isId(req.params.id)) return fail(res, 400, 'Mã đơn không hợp lệ');
  const r = await request({ id: [sql.Int, Number(req.params.id)], uid: [sql.Int, req.userId] });
  const { recordsets: [orders, items, toppings] } = await r.query(
    `SELECT * FROM orders WHERE id = @id AND user_id = @uid;
     SELECT oi.* FROM order_items oi JOIN orders o ON o.id = oi.order_id
       WHERE o.id = @id AND o.user_id = @uid;
     SELECT t.* FROM order_item_toppings t
       JOIN order_items oi ON oi.id = t.order_item_id
       JOIN orders o ON o.id = oi.order_id
       WHERE o.id = @id AND o.user_id = @uid;`);
  if (!orders.length) return fail(res, 404, 'Không tìm thấy đơn');
  res.json({
    ...orders[0],
    items: items.map((i) => ({ ...i, toppings: toppings.filter((t) => t.order_item_id === i.id) })),
  });
}));

app.use('/api/admin', require('./admin')({ sql, request, wrap, fail, isId }));

app.use((err, req, res, next) => {
  if ([2601, 2627].includes(err.number)) return fail(res, 409, 'Tên đã tồn tại');
  if (err.number === 547) return fail(res, 400, 'Dữ liệu vi phạm ràng buộc');
  const status = { 50005: 409, 50006: 409, 50009: 409, 50010: 400, 50011: 400 }[err.number];
  if (status) return fail(res, status, err.message);
  if (err.type === 'entity.parse.failed') return fail(res, 400, 'JSON không hợp lệ');
  console.error(err);
  fail(res, 500, 'Lỗi máy chủ');
});

app.listen(process.env.PORT || 3000);
