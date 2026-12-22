const express = require('express');

module.exports = ({ sql, request, wrap, fail, isId }) => {
  const router = express.Router();

  // BR-13: đọc role từ CSDL, không tin role do client gửi
  router.use(wrap(async (req, res, next) => {
    const r = await request({ uid: [sql.Int, req.userId] });
    const { recordset } = await r.query('SELECT role FROM users WHERE id = @uid');
    if (recordset[0]?.role !== 'admin') return fail(res, 403, 'Không có quyền admin');
    next();
  }));

  const STATUS = ['available', 'sold_out', 'hidden'];
  const posInt = (v) => Number.isInteger(v) && v > 0 && v <= 2147483647;
  const rules = {
    categoryId: posInt,
    name: (v) => typeof v === 'string' && v.trim() !== '' && v.length <= 100,
    basePrice: posInt,
    imageUrl: (v) => typeof v === 'string' && v.length <= 255,
    status: (v) => STATUS.includes(v),
  };
  const invalid = (body, required) =>
    required.find((k) => body[k] === undefined) ||
    Object.keys(rules).find((k) => body[k] !== undefined && !rules[k](body[k]));
  const drinkParams = (b) => ({
    category_id: [sql.Int, b.categoryId ?? null],
    name: [sql.NVarChar(100), b.name?.trim() ?? null],
    base_price: [sql.Int, b.basePrice ?? null],
    image_url: [sql.VarChar(255), b.imageUrl ?? null],
    status: [sql.VarChar(15), b.status ?? null],
  });

  router.get('/drinks', wrap(async (req, res) => {
    const r = await request({});
    res.json((await r.query('SELECT * FROM drinks ORDER BY id')).recordset);
  }));

  router.post('/drinks', wrap(async (req, res) => {
    const body = req.body || {};
    const bad = invalid(body, ['categoryId', 'name', 'basePrice']);
    if (bad) return fail(res, 400, `Trường không hợp lệ: ${bad}`);
    const r = await request(drinkParams(body));
    const result = await r.query(
      `INSERT INTO drinks (category_id, name, base_price, image_url, status)
       OUTPUT inserted.*
       VALUES (@category_id, @name, @base_price, @image_url, ISNULL(@status, 'available'))`);
    res.status(201).json(result.recordset[0]);
  }));

  router.patch('/drinks/:id', wrap(async (req, res) => {
    const body = req.body || {};
    if (!isId(req.params.id)) return fail(res, 400, 'Mã món không hợp lệ');
    const bad = invalid(body, []);
    if (bad) return fail(res, 400, `Trường không hợp lệ: ${bad}`);
    const r = await request({ ...drinkParams(body), id: [sql.Int, Number(req.params.id)] });
    const result = await r.query(
      `UPDATE drinks SET
         category_id = ISNULL(@category_id, category_id), name = ISNULL(@name, name),
         base_price = ISNULL(@base_price, base_price), image_url = ISNULL(@image_url, image_url),
         status = ISNULL(@status, status)
       OUTPUT inserted.*
       WHERE id = @id`);
    if (!result.recordset.length) return fail(res, 404, 'Không tìm thấy món');
    res.json(result.recordset[0]);
  }));

  const ORDER_STATUS = ['pending', 'preparing', 'delivering', 'completed', 'cancelled'];

  router.get('/orders', wrap(async (req, res) => {
    const { status } = req.query;
    if (status !== undefined && !ORDER_STATUS.includes(status))
      return fail(res, 400, 'Trạng thái không hợp lệ');
    const r = await request({ status: [sql.VarChar(10), status ?? null] });
    const result = await r.query(
      `SELECT id, user_id, receive_method, address, total, status, created_at FROM orders
       WHERE @status IS NULL OR status = @status ORDER BY created_at DESC, id DESC`);
    res.json(result.recordset);
  }));

  router.patch('/orders/:id/status', wrap(async (req, res) => {
    const status = req.body?.status;
    if (!isId(req.params.id) || !ORDER_STATUS.includes(status))
      return fail(res, 400, 'Mã đơn hoặc trạng thái không hợp lệ');
    const params = { id: [sql.Int, Number(req.params.id)], status: [sql.VarChar(10), status] };
    // Thứ tự trạng thái do trigger TR_orders_status_flow kiểm tra
    const upd = await (await request(params)).query(
      'UPDATE orders SET status = @status WHERE id = @id AND status <> @status');
    if (upd.rowsAffected[0]) return res.json({ id: Number(req.params.id), status });
    const found = await (await request(params)).query('SELECT 1 AS x FROM orders WHERE id = @id');
    if (!found.recordset.length) return fail(res, 404, 'Không tìm thấy đơn');
    fail(res, 409, 'Đơn đã ở trạng thái này');
  }));

  return router;
};
