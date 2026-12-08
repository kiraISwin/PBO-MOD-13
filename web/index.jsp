<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Index - Inventaris Barang</title>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; font-family: 'Segoe UI', -apple-system, sans-serif; }
        body {
            background: #f5e6e2;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 24px;
            color: #2d2a2a;
        }
        .app-shell {
            width: 100%;
            max-width: 1200px;
            min-height: 640px;
            background: #faf6f5;
            border-radius: 26px;
            box-shadow: 0 24px 60px rgba(173, 76, 52, 0.14);
            display: flex;
            overflow: hidden;
        }
        .sidebar-wrap {
            width: 96px;
            background: #faf6f5;
            display: flex;
            flex-direction: column;
            align-items: center;
            flex-shrink: 0;
        }
        .brand {
            height: 76px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 800;
            font-size: 0.78rem;
            letter-spacing: 0.08em;
            color: #df5c3c;
        }
        .sidebar {
            flex: 1;
            width: 100%;
            background: linear-gradient(180deg, #eb6e4d 0%, #c84225 100%);
            border-top-right-radius: 42px;
            display: flex;
            flex-direction: column;
            align-items: center;
            padding: 28px 0;
            gap: 18px;
        }
        .avatar {
            width: 42px;
            height: 42px;
            border-radius: 50%;
            background: #ffe9e2;
            border: 2px solid rgba(255,255,255,0.6);
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 700;
            color: #c84225;
            font-size: 0.85rem;
            margin-bottom: 10px;
        }
        .nav-item {
            position: relative;
            width: 100%;
            height: 46px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: rgba(255,255,255,0.72);
            text-decoration: none;
            transition: color 0.2s;
        }
        .nav-item:hover, .nav-item.active { color: #ffffff; }
        .nav-item.active::after {
            content: "";
            position: absolute;
            right: 0;
            top: 8px;
            bottom: 8px;
            width: 4px;
            background: #ffffff;
            border-radius: 4px 0 0 4px;
        }
        .main-content {
            flex: 1;
            padding: 40px 48px;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }
        .hero-card {
            background: #ffffff;
            border-radius: 22px;
            padding: 48px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.03);
            max-width: 680px;
        }
        .pill-badge {
            display: inline-block;
            background: #fdebe6;
            color: #d95232;
            font-size: 0.78rem;
            font-weight: 700;
            padding: 6px 14px;
            border-radius: 999px;
            margin-bottom: 18px;
        }
        h1 {
            font-size: 2rem;
            color: #262323;
            margin-bottom: 12px;
            font-weight: 700;
        }
        p {
            color: #7c7575;
            line-height: 1.65;
            margin-bottom: 30px;
            font-size: 0.98rem;
        }
        .btn-row {
            display: flex;
            gap: 14px;
            flex-wrap: wrap;
        }
        .btn {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 13px 26px;
            border-radius: 12px;
            text-decoration: none;
            font-weight: 600;
            font-size: 0.92rem;
            transition: transform 0.15s, box-shadow 0.2s;
        }
        .btn:hover { transform: translateY(-1px); }
        .btn-coral {
            background: linear-gradient(135deg, #eb6e4d, #cf4627);
            color: #ffffff;
            box-shadow: 0 8px 20px rgba(223, 92, 60, 0.28);
        }
        .btn-soft {
            background: #f3ecea;
            color: #5c5353;
        }
    </style>
</head>
<body>
    <div class="app-shell">
        <div class="sidebar-wrap">
            <div class="brand">BARANGKU</div>
            <aside class="sidebar">
                <div class="avatar">TP</div>
                <a href="index.jsp" class="nav-item active" title="Halaman Index">
                    <svg width="22" height="22" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><rect x="3" y="3" width="7" height="7" rx="1.5"/><rect x="14" y="3" width="7" height="7" rx="1.5"/><rect x="3" y="14" width="7" height="7" rx="1.5"/><rect x="14" y="14" width="7" height="7" rx="1.5"/></svg>
                </a>
                <a href="product/view.jsp" class="nav-item" title="Daftar Barang">
                    <svg width="22" height="22" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path d="M21 16V8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16z"/><polyline points="3.27 6.96 12 12.01 20.73 6.96"/><line x1="12" y1="22.08" x2="12" y2="12"/></svg>
                </a>
                <a href="product/add.jsp" class="nav-item" title="Tambah Barang">
                    <svg width="22" height="22" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><line x1="12" y1="8" x2="12" y2="16"/><line x1="8" y1="12" x2="16" y2="12"/></svg>
                </a>
            </aside>
        </div>

        <main class="main-content">
            <div class="hero-card">
                <span class="pill-badge">TP MODUL 13 • JAVA EE &amp; JDBC</span>
                <h1>Dashboard Manajemen Barang</h1>
                <p>Kelola stok, kategori, dan harga barang pada database <strong>db_barang</strong> melalui antarmuka JSP yang terhubung langsung dengan MySQL.</p>
                <div class="btn-row">
                    <a href="product/view.jsp" class="btn btn-coral">Buka Daftar Barang</a>
                    <a href="index.jsp" class="btn btn-soft">Halaman Index</a>
                </div>
            </div>
        </main>
    </div>
</body>
</html>