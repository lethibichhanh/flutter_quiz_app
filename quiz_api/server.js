const express = require('express');
const { Pool } = require('pg');
const cors = require('cors');

const app = express();
app.use(cors());
app.use(express.json());

// Kết nối PostgreSQL
const pool = new Pool({
  user: 'postgres',       // user pgAdmin
  host: 'localhost',      // nếu deploy thì đổi sang IP server
  database: 'quizapp',    // tên database
  password: '123456',     // mật khẩu
  port: 5432,             // cổng mặc định
});

// Lấy danh sách topics
app.get('/api/topics', async (req, res) => {
  try {
    const result = await pool.query('SELECT * FROM topics');
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Lấy câu hỏi theo topic
app.get('/api/questions/:topicId', async (req, res) => {
  const { topicId } = req.params;
  try {
    const result = await pool.query(
      'SELECT * FROM questions WHERE topic_id = $1',
      [topicId]
    );
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Đăng ký user
app.post('/api/register', async (req, res) => {
  const { email, password, fullname } = req.body;
  try {
    const result = await pool.query(
      'INSERT INTO users (email, password, fullname) VALUES ($1, $2, $3) RETURNING id',
      [email, password, fullname]
    );
    res.json({ userId: result.rows[0].id });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Lưu kết quả thi
app.post('/api/results', async (req, res) => {
  const { user_id, topic_id, score, correct, incorrect, fail_mandatory } = req.body;
  try {
    const result = await pool.query(
      `INSERT INTO results (user_id, topic_id, score, correct, incorrect, fail_mandatory, created_at)
       VALUES ($1, $2, $3, $4, $5, $6, NOW())
       RETURNING id`,
      [user_id, topic_id, score, correct, incorrect, fail_mandatory]
    );
    res.json({ resultId: result.rows[0].id });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Chạy server
app.listen(3000, () => {
  console.log('Server chạy ở http://localhost:3000');
});
