const express = require('express');
const path = require('path');
const morgan = require('morgan');

const app = express();
const PORT = process.env.PORT || 3000;

// Disable ETag generation globally for all responses
app.set('etag', false);

// Set EJS as the view engine
app.set('view engine', 'ejs');
app.set('views', path.join(__dirname, 'views'));

// HTTP request logging
app.use(morgan('combined'));

// Disable caching on all responses
app.use((req, res, next) => {
  res.setHeader('Cache-Control', 'no-store');
  next();
});

// Serve static files with caching fully disabled
app.use(express.static(path.join(__dirname, 'public'), {
  etag: false,
  lastModified: false,
  setHeaders: (res) => {
    res.setHeader('Cache-Control', 'no-store');
  },
}));

// Route: Display all HTTP request headers
app.get('/', (req, res) => {
  const headers = req.headers;
  const headerEntries = Object.entries(headers).map(([key, value]) => ({ key, value }));

  res.render('index', {
    title: 'HTTP Request Headers',
    headers: headerEntries,
    requestInfo: {
      method: req.method,
      url: req.url,
      httpVersion: req.httpVersion,
      ip: req.ip || req.connection.remoteAddress,
    },
  });
});

// Route: Admin page
app.get('/admin', (req, res) => {
  res.render('admin');
});

// Route: Return headers as pretty-printed JSON
app.get('/api/headers', (req, res) => {
  const payload = {
    requestInfo: {
      method: req.method,
      url: req.url,
      httpVersion: req.httpVersion,
      ip: req.ip || req.connection.remoteAddress,
    },
    headers: req.headers,
  };
  res.setHeader('Content-Type', 'application/json');
  res.send(JSON.stringify(payload, null, 2));
});

app.listen(PORT, () => {
  console.log(`Server is running on http://localhost:${PORT}`);
});
