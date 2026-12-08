<%@page import="java.sql.*"%>
<%@page import="config.JDBC"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    request.setCharacterEncoding("UTF-8");
    String idParam = request.getParameter("id");
    String errorMsg = null;

    if (idParam == null || idParam.trim().isEmpty()) {
        response.sendRedirect("view.jsp");
        return;
    }

    int id = 0;
    try {
        id = Integer.parseInt(idParam.trim());
    } catch (NumberFormatException e) {
        response.sendRedirect("view.jsp");
        return;
    }

    String namaBarang = "";
    String kategori = "";
    int harga = 0;
    int stok = 0;
    JDBC db = new JDBC();

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        namaBarang = request.getParameter("nama_barang");
        kategori = request.getParameter("kategori");
        String hargaStr = request.getParameter("harga");
        String stokStr = request.getParameter("stok");

        if (namaBarang != null && !namaBarang.trim().isEmpty()
                && kategori != null && !kategori.trim().isEmpty()
                && hargaStr != null && stokStr != null) {
            Connection conn = null;
            PreparedStatement ps = null;
            try {
                harga = Integer.parseInt(hargaStr.trim());
                stok = Integer.parseInt(stokStr.trim());

                conn = db.getConnection();
                ps = conn.prepareStatement("UPDATE barang SET nama_barang = ?, kategori = ?, harga = ?, stok = ? WHERE id = ?");
                ps.setString(1, namaBarang.trim());
                ps.setString(2, kategori.trim());
                ps.setInt(3, harga);
                ps.setInt(4, stok);
                ps.setInt(5, id);
                ps.executeUpdate();

                response.sendRedirect("view.jsp?selected=" + id);
                return;
            } catch (NumberFormatException e) {
                errorMsg = "Harga dan stok harus berupa angka yang valid.";
            } catch (SQLException e) {
                errorMsg = "Gagal memperbarui data: " + e.getMessage();
            } finally {
                if (ps != null) try { ps.close(); } catch (SQLException ignored) {}
                db.disconnect();
            }
        } else {
            errorMsg = "Semua kolom wajib diisi.";
        }
    } else {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = db.getConnection();
            ps = conn.prepareStatement("SELECT nama_barang, kategori, harga, stok FROM barang WHERE id = ?");
            ps.setInt(1, id);
            rs = ps.executeQuery();
            if (rs.next()) {
                namaBarang = rs.getString("nama_barang");
                kategori = rs.getString("kategori");
                harga = rs.getInt("harga");
                stok = rs.getInt("stok");
            } else {
                response.sendRedirect("view.jsp");
                return;
            }
        } catch (SQLException e) {
            errorMsg = "Gagal memuat data: " + e.getMessage();
        } finally {
            if (rs != null) try { rs.close(); } catch (SQLException ignored) {}
            if (ps != null) try { ps.close(); } catch (SQLException ignored) {}
            db.disconnect();
        }
    }
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Barang - Inventaris</title>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; font-family: 'Segoe UI', -apple-system, sans-serif; }
        body {
            background: #f5e6e2;
            min-height: 100vh;
            padding: 20px;
            display: flex;
            justify-content: center;
            align-items: center;
            color: #2f2b2b;
        }
        .app-shell {
            width: 100%;
            max-width: 1100px;
            min-height: 600px;
            background: #faf6f5;
            border-radius: 26px;
            box-shadow: 0 24px 60px rgba(173, 76, 52, 0.14);
            display: flex;
            overflow: hidden;
        }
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
        .main-content {
            flex: 1;
            padding: 40px;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .form-card {
            background: #ffffff;
            width: 100%;
            max-width: 520px;
            border-radius: 20px;
            padding: 36px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.03);
        }
        h2 { font-size: 1.4rem; margin-bottom: 6px; color: #262323; }
        .subtitle { font-size: 0.86rem; color: #8c8383; margin-bottom: 24px; }
        .form-group { margin-bottom: 16px; }
        label { display: block; font-size: 0.84rem; font-weight: 600; color: #4d4646; margin-bottom: 6px; }
        input {
            width: 100%;
            padding: 11px 14px;
            border: 1px solid #eadfd9;
            border-radius: 10px;
            font-size: 0.92rem;
            background: #fcfaf9;
        }
        input:focus {
            outline: none;
            border-color: #e35d3b;
            background: #ffffff;
            box-shadow: 0 0 0 3px rgba(227, 93, 59, 0.14);
        }
        .actions { display: flex; gap: 12px; margin-top: 24px; }
        .btn {
            flex: 1;
            padding: 12px;
            border-radius: 12px;
            font-weight: 600;
            font-size: 0.9rem;
            text-align: center;
            text-decoration: none;
            border: none;
            cursor: pointer;
        }
        .btn-coral {
            background: linear-gradient(135deg, #eb6e4d, #ce4728);
            color: #ffffff;
            box-shadow: 0 8px 20px rgba(223, 92, 60, 0.25);
        }
        .btn-soft { background: #f3ecea; color: #5c5353; }
        .error {
            background: #fee2e2;
            color: #991b1b;
            padding: 10px 14px;
            border-radius: 10px;
            font-size: 0.85rem;
            margin-bottom: 16px;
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

        <main class="main-content">
            <div class="form-card">
                <h2>Edit Data Barang (#<%= id %>)</h2>
                <p class="subtitle">Perbarui informasi barang lalu simpan perubahan.</p>

                <% if (errorMsg != null) { %>
                    <div class="error"><%= errorMsg %></div>
                <% } %>

                <form method="POST" action="edit.jsp?id=<%= id %>">
                    <div class="form-group">
                        <label for="nama_barang">Nama Barang</label>
                        <input type="text" id="nama_barang" name="nama_barang" value="<%= namaBarang %>" required>
                    </div>
                    <div class="form-group">
                        <label for="kategori">Kategori</label>
                        <input type="text" id="kategori" name="kategori" value="<%= kategori %>" required>
                    </div>
                    <div class="form-group">
                        <label for="harga">Harga (Rp)</label>
                        <input type="number" id="harga" name="harga" min="0" value="<%= harga %>" required>
                    </div>
                    <div class="form-group">
                        <label for="stok">Stok</label>
                        <input type="number" id="stok" name="stok" min="0" value="<%= stok %>" required>
                    </div>
                    <div class="actions">
                        <a href="view.jsp" class="btn btn-soft">Batal</a>
                        <button type="submit" class="btn btn-coral">Simpan Perubahan</button>
                    </div>
                </form>
            </div>
        </main>
    </div>
</body>
</html>