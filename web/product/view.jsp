<%@page import="java.sql.*"%>
<%@page import="java.text.NumberFormat"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.Date"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Locale"%>
<%@page import="config.JDBC"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String keyword = request.getParameter("q");
    if (keyword == null) keyword = "";
    String selectedParam = request.getParameter("selected");
    int selectedId = -1;
    if (selectedParam != null && !selectedParam.trim().isEmpty()) {
        try { selectedId = Integer.parseInt(selectedParam.trim()); } catch (NumberFormatException ignored) {}
    }

    JDBC db = new JDBC();
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    List<String[]> rows = new ArrayList<String[]>();
    int totalBarang = 0;
    int totalStok = 0;
    long totalHarga = 0;
    String dbError = null;

    try {
        conn = db.getConnection();
        if (conn != null) {
            String sql = "SELECT id, nama_barang, kategori, harga, stok FROM barang";
            if (!keyword.trim().isEmpty()) {
                sql += " WHERE nama_barang LIKE ? OR kategori LIKE ?";
            }
            sql += " ORDER BY id ASC";

            ps = conn.prepareStatement(sql);
            if (!keyword.trim().isEmpty()) {
                String like = "%" + keyword.trim() + "%";
                ps.setString(1, like);
                ps.setString(2, like);
            }
            rs = ps.executeQuery();
            while (rs.next()) {
                int id = rs.getInt("id");
                String nama = rs.getString("nama_barang");
                String kat = rs.getString("kategori");
                int harga = rs.getInt("harga");
                int stok = rs.getInt("stok");

                rows.add(new String[]{
                    String.valueOf(id), nama, kat, String.valueOf(harga), String.valueOf(stok)
                });
                totalBarang++;
                totalStok += stok;
                totalHarga += harga;
            }
        } else {
            dbError = db.getMessage();
        }
    } catch (SQLException e) {
        dbError = e.getMessage();
    } finally {
        if (rs != null) try { rs.close(); } catch (SQLException ignored) {}
        if (ps != null) try { ps.close(); } catch (SQLException ignored) {}
        db.disconnect();
    }

    String[] activeItem = null;
    if (!rows.isEmpty()) {
        activeItem = rows.get(0);
        if (selectedId != -1) {
            for (String[] r : rows) {
                if (Integer.parseInt(r[0]) == selectedId) {
                    activeItem = r;
                    break;
                }
            }
        }
        selectedId = Integer.parseInt(activeItem[0]);
    }

    NumberFormat rupiah = NumberFormat.getCurrencyInstance(new Locale("id", "ID"));
    rupiah.setMaximumFractionDigits(0);
    String avgHargaStr = totalBarang > 0 ? rupiah.format(totalHarga / totalBarang) : "Rp0";
    String todayStr = new SimpleDateFormat("HH:mm  EEEE, d MMM yyyy", new Locale("id", "ID")).format(new Date());
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Daftar Barang - Inventaris</title>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; font-family: 'Segoe UI', -apple-system, sans-serif; }
        body {
            background: #f5e6e2;
            min-height: 100vh;
            padding: 20px;
            display: flex;
            justify-content: center;
            align-items: flex-start;
            color: #2f2b2b;
        }
        .app-shell {
            width: 100%;
            max-width: 1280px;
            min-height: 680px;
            background: #faf6f5;
            border-radius: 26px;
            box-shadow: 0 24px 60px rgba(173, 76, 52, 0.14);
            display: flex;
            overflow: hidden;
        }
        /* Sidebar */
        .sidebar-wrap {
            width: 88px;
            background: #faf6f5;
            display: flex;
            flex-direction: column;
            align-items: center;
            flex-shrink: 0;
        }
        .brand {
            height: 74px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 800;
            font-size: 0.72rem;
            letter-spacing: 0.08em;
            color: #df5c3c;
        }
        .sidebar {
            flex: 1;
            width: 100%;
            background: linear-gradient(180deg, #eb6e4d 0%, #c84225 100%);
            border-top-right-radius: 40px;
            display: flex;
            flex-direction: column;
            align-items: center;
            padding: 26px 0;
            gap: 16px;
        }
        .avatar {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            background: #ffe9e2;
            border: 2px solid rgba(255,255,255,0.6);
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 700;
            color: #c84225;
            font-size: 0.82rem;
            margin-bottom: 10px;
        }
        .nav-item {
            position: relative;
            width: 100%;
            height: 44px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: rgba(255,255,255,0.72);
            text-decoration: none;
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

        /* Center Content */
        .center-pane {
            flex: 1;
            padding: 24px 26px;
            min-width: 0;
        }
        .topbar {
            display: flex;
            gap: 14px;
            margin-bottom: 20px;
            align-items: center;
        }
        .search-form {
            flex: 1;
            display: flex;
            background: #ffffff;
            border-radius: 12px;
            padding: 4px 4px 4px 16px;
            box-shadow: 0 4px 14px rgba(0,0,0,0.03);
            align-items: center;
        }
        .search-form input {
            flex: 1;
            border: none;
            outline: none;
            font-size: 0.88rem;
            color: #3f3a3a;
            background: transparent;
        }
        .search-btn {
            width: 36px;
            height: 36px;
            border: none;
            border-radius: 10px;
            background: #e35d3b;
            color: #ffffff;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .date-pill {
            background: #ffffff;
            padding: 12px 18px;
            border-radius: 12px;
            font-size: 0.82rem;
            color: #6b6464;
            box-shadow: 0 4px 14px rgba(0,0,0,0.03);
            white-space: nowrap;
        }

        /* Stats Row */
        .stats-row {
            display: grid;
            grid-template-columns: 2.1fr 1fr;
            gap: 16px;
            margin-bottom: 24px;
        }
        .stats-card {
            background: #ffffff;
            border-radius: 16px;
            padding: 18px 22px;
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 12px;
            box-shadow: 0 6px 20px rgba(0,0,0,0.03);
        }
        .stat-label { font-size: 0.74rem; color: #9c9494; margin-bottom: 4px; }
        .stat-val { font-size: 1.45rem; font-weight: 700; color: #262323; }
        .stat-sub { font-size: 0.72rem; color: #5bb381; margin-top: 4px; font-weight: 600; }
        .promo-card {
            background: linear-gradient(135deg, #eb6e4d, #ce4728);
            border-radius: 16px;
            padding: 18px 20px;
            color: #ffffff;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            box-shadow: 0 10px 24px rgba(223, 92, 60, 0.25);
        }
        .promo-card small { font-size: 0.7rem; opacity: 0.85; letter-spacing: 0.04em; }
        .promo-card h3 { font-size: 0.96rem; margin: 2px 0 6px; }
        .promo-card p { font-size: 0.75rem; opacity: 0.9; line-height: 1.4; }

        /* Table List */
        .section-head {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 12px;
        }
        .section-head h2 { font-size: 1.25rem; font-weight: 600; color: #2a2626; }
        .btn-add-top {
            background: #e35d3b;
            color: #ffffff;
            text-decoration: none;
            padding: 8px 16px;
            border-radius: 10px;
            font-size: 0.84rem;
            font-weight: 600;
        }
        .list-header, .list-row {
            display: grid;
            grid-template-columns: 0.55fr 1.9fr 1.1fr 1.1fr 0.7fr 1.1fr;
            align-items: center;
            padding: 0 18px;
            gap: 10px;
        }
        .list-header {
            font-size: 0.78rem;
            color: #7c7575;
            font-weight: 600;
            margin-bottom: 10px;
        }
        .list-row {
            background: #ffffff;
            border-radius: 14px;
            padding-top: 13px;
            padding-bottom: 13px;
            margin-bottom: 10px;
            font-size: 0.86rem;
            box-shadow: 0 4px 14px rgba(0,0,0,0.025);
            transition: all 0.18s ease;
        }
        .list-row:hover {
            transform: translateY(-1px);
            box-shadow: 0 8px 20px rgba(227, 93, 59, 0.12);
        }
        .list-row.active-row {
            background: linear-gradient(90deg, #eb6e4d, #df5837);
            color: #ffffff;
            box-shadow: 0 10px 24px rgba(223, 88, 55, 0.28);
        }
        .row-link {
            color: inherit;
            text-decoration: none;
            font-weight: 600;
        }
        .badge-kat {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 8px;
            font-size: 0.75rem;
            font-weight: 600;
            background: #5ea9e6;
            color: #ffffff;
            text-align: center;
        }
        .active-row .badge-kat {
            background: rgba(255,255,255,0.22);
            color: #ffffff;
        }
        .btn-edit {
            display: inline-block;
            text-decoration: none;
            background: #f3ecea;
            color: #c84225;
            padding: 6px 12px;
            border-radius: 8px;
            font-size: 0.78rem;
            font-weight: 600;
            text-align: center;
        }
        .active-row .btn-edit {
            background: #ffffff;
            color: #d95232;
        }

        /* Right Detail Panel */
        .right-pane {
            width: 290px;
            background: #ffffff;
            padding: 26px 22px;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            border-left: 1px solid #f2e9e6;
            flex-shrink: 0;
        }
        .right-pane h3 {
            font-size: 1rem;
            font-weight: 600;
            margin-bottom: 14px;
            color: #262323;
        }
        .preview-box {
            background: #f9f6f5;
            border-radius: 16px;
            padding: 20px 16px;
            text-align: center;
            margin-bottom: 20px;
        }
        .preview-icon {
            width: 56px;
            height: 56px;
            margin: 0 auto 12px;
            border-radius: 14px;
            background: #fdebe6;
            color: #df5c3c;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .preview-title { font-weight: 700; font-size: 0.95rem; margin-bottom: 4px; }
        .preview-sub { font-size: 0.78rem; color: #8c8383; }
        .detail-list {
            border-top: 1px solid #f2ecea;
            border-bottom: 1px solid #f2ecea;
            padding: 16px 0;
            margin-bottom: 20px;
        }
        .detail-item {
            display: flex;
            justify-content: space-between;
            font-size: 0.82rem;
            margin-bottom: 10px;
        }
        .detail-item:last-child { margin-bottom: 0; }
        .detail-item span:first-child { color: #6b6464; font-weight: 500; }
        .detail-item span:last-child { color: #9c9494; font-weight: 600; }
        .btn-cta-full {
            display: block;
            width: 100%;
            text-align: center;
            background: linear-gradient(135deg, #eb6e4d, #ce4728);
            color: #ffffff;
            text-decoration: none;
            padding: 13px;
            border-radius: 12px;
            font-weight: 600;
            font-size: 0.9rem;
            box-shadow: 0 8px 20px rgba(223, 92, 60, 0.25);
        }
        .empty-box {
            background: #ffffff;
            border-radius: 14px;
            padding: 28px;
            text-align: center;
            color: #8c8383;
            font-size: 0.9rem;
        }
        @media (max-width: 1024px) {
            .app-shell { flex-direction: column; }
            .sidebar-wrap { width: 100%; height: auto; }
            .sidebar { border-top-right-radius: 0; flex-direction: row; justify-content: center; padding: 12px; }
            .right-pane { width: 100%; border-left: none; border-top: 1px solid #f2e9e6; }
        }
    </style>
</head>
<body>
    <div class="app-shell">
        <div class="sidebar-wrap">
            <div class="brand">BARANGKU</div>
            <aside class="sidebar">
                <div class="avatar">TP</div>
                <a href="../index.jsp" class="nav-item" title="Index">
                    <svg width="20" height="20" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><rect x="3" y="3" width="7" height="7" rx="1.5"/><rect x="14" y="3" width="7" height="7" rx="1.5"/><rect x="3" y="14" width="7" height="7" rx="1.5"/><rect x="14" y="14" width="7" height="7" rx="1.5"/></svg>
                </a>
                <a href="view.jsp" class="nav-item active" title="Daftar Barang">
                    <svg width="20" height="20" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path d="M21 16V8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16z"/><polyline points="3.27 6.96 12 12.01 20.73 6.96"/><line x1="12" y1="22.08" x2="12" y2="12"/></svg>
                </a>
                <a href="add.jsp" class="nav-item" title="Tambah Barang">
                    <svg width="20" height="20" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><line x1="12" y1="8" x2="12" y2="16"/><line x1="8" y1="12" x2="16" y2="12"/></svg>
                </a>
            </aside>
        </div>

        <main class="center-pane">
            <div class="topbar">
                <form class="search-form" method="GET" action="view.jsp">
                    <input type="text" name="q" value="<%= keyword %>" placeholder="Cari nama barang atau kategori...">
                    <button type="submit" class="search-btn" title="Cari">
                        <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2.2" viewBox="0 0 24 24"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
                    </button>
                </form>
                <div class="date-pill"><%= todayStr %></div>
            </div>

            <div class="stats-row">
                <div class="stats-card">
                    <div>
                        <div class="stat-label">Total Barang</div>
                        <div class="stat-val"><%= totalBarang %></div>
                        <div class="stat-sub">Database db_barang</div>
                    </div>
                    <div>
                        <div class="stat-label">Total Stok</div>
                        <div class="stat-val"><%= totalStok %></div>
                        <div class="stat-sub">Unit tersedia</div>
                    </div>
                    <div>
                        <div class="stat-label">Rata-rata Harga</div>
                        <div class="stat-val" style="font-size:1.15rem; padding-top:4px;"><%= avgHargaStr %></div>
                        <div class="stat-sub">Per item</div>
                    </div>
                </div>
                <div class="promo-card">
                    <small>BARANGKU • INFO</small>
                    <div>
                        <h3>Database Terhubung</h3>
                        <p>Klik tombol Add Barang untuk menambah data baru ke MySQL.</p>
                    </div>
                </div>
            </div>

            <div class="section-head">
                <h2>Daftar Barang</h2>
                <a href="add.jsp" class="btn-add-top">+ Add Barang</a>
            </div>

            <div class="list-header">
                <div>ID</div>
                <div>Nama Barang</div>
                <div>Kategori</div>
                <div>Harga</div>
                <div>Stok</div>
                <div>Action</div>
            </div>

            <% if (dbError != null) { %>
                <div class="empty-box">Gagal terhubung ke database: <%= dbError %></div>
            <% } else if (rows.isEmpty()) { %>
                <div class="empty-box">Data barang tidak ditemukan.</div>
            <% } else {
                for (String[] r : rows) {
                    int id = Integer.parseInt(r[0]);
                    boolean isActive = (id == selectedId);
                    int harga = Integer.parseInt(r[3]);
            %>
            <div class="list-row <%= isActive ? "active-row" : "" %>">
                <div>#<%= r[0] %></div>
                <div>
                    <a href="view.jsp?selected=<%= r[0] %><%= !keyword.isEmpty() ? "&q=" + keyword : "" %>" class="row-link"><%= r[1] %></a>
                </div>
                <div><span class="badge-kat"><%= r[2] %></span></div>
                <div><%= rupiah.format(harga) %></div>
                <div><%= r[4] %></div>
                <div>
                    <a href="edit.jsp?id=<%= r[0] %>" class="btn-edit">Edit Barang</a>
                </div>
            </div>
            <%  }
            } %>
        </main>

        <aside class="right-pane">
            <div>
                <h3>Detail Barang</h3>
                <% if (activeItem != null) { %>
                <div class="preview-box">
                    <div class="preview-icon">
                        <svg width="28" height="28" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path d="M21 16V8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16z"/></svg>
                    </div>
                    <div class="preview-title"><%= activeItem[1] %></div>
                    <div class="preview-sub">Kategori: <%= activeItem[2] %></div>
                </div>

                <div class="detail-list">
                    <div class="detail-item">
                        <span>ID Barang</span>
                        <span>#<%= activeItem[0] %></span>
                    </div>
                    <div class="detail-item">
                        <span>Kategori</span>
                        <span><%= activeItem[2] %></span>
                    </div>
                    <div class="detail-item">
                        <span>Harga Satuan</span>
                        <span><%= rupiah.format(Integer.parseInt(activeItem[3])) %></span>
                    </div>
                    <div class="detail-item">
                        <span>Jumlah Stok</span>
                        <span><%= activeItem[4] %> unit</span>
                    </div>
                </div>
                <% } else { %>
                <div class="preview-box">
                    <div class="preview-title">Belum ada data</div>
                    <div class="preview-sub">Silakan tambahkan barang baru.</div>
                </div>
                <% } %>
            </div>

            <a href="add.jsp" class="btn-cta-full">+ Add Barang Baru</a>
        </aside>
    </div>
</body>
</html>