from flask import Flask, request, jsonify
from flask_cors import CORS
import mysql.connector

app = Flask(__name__)
CORS(app)  # Izinkan Flutter mengakses API ini

# Konfigurasi Koneksi ke MySQL (Port 3307)
def get_db_connection():
    return mysql.connector.connect(
        host="localhost",
        user="root",
        password="",          # Kosongkan jika XAMPP default tanpa password
        database="translate_app",
        port=3307             # Menggunakan port 3307 XAMPP kamu
    )

# -------------------------------------------------------------
# 1. API REGISTER (Daftar Akun Baru)
# -------------------------------------------------------------
@app.route('/api/register', methods=['POST'])
def register():
    data = request.json or {}
    
    # Ambil username/name, email, dan password dari payload Flutter
    username = data.get('username') or data.get('name')
    email = data.get('email')
    password = data.get('password')

    if not username or not password:
        return jsonify({"message": "Username/Email dan Password wajib diisi!"}), 400

    conn = get_db_connection()
    cursor = conn.cursor()

    try:
        # Cek apakah kolom email ada atau tidak di tabel 'users', lalu kueri disesuaikan
        # Masukkan user baru ke tabel users
        cursor.execute("INSERT INTO users (username, password) VALUES (%s, %s)", (username, password))
        conn.commit()
        user_id = cursor.lastrowid

        # Inisialisasi data streak awal (0 hari) untuk user baru
        cursor.execute("INSERT INTO user_streaks (user_id, current_streak, max_streak) VALUES (%s, 0, 0)", (user_id,))
        conn.commit()

        return jsonify({"message": "Registrasi berhasil! Silakan login.", "user_id": user_id}), 201

    except mysql.connector.Error as err:
        # Jika username/email sudah terdaftar di MySQL (Error 1062 = Duplicate entry)
        if err.errno == 1062:
            return jsonify({"message": "Username/Email sudah terdaftar!"}), 409
        return jsonify({"message": f"Database Error: {err}"}), 400

    finally:
        cursor.close()
        conn.close()

# -------------------------------------------------------------
# 2. API LOGIN & CEK STREAK (User belum register tidak akan bisa login)
# -------------------------------------------------------------
@app.route('/api/login', methods=['POST'])
def login():
    data = request.json or {}
    username = data.get('username') or data.get('email')
    password = data.get('password')

    if not username or not password:
        return jsonify({"message": "Username/Email dan Password wajib diisi!"}), 400

    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)

    # Cek kecocokan Username/Email & Password di MySQL
    cursor.execute("SELECT * FROM users WHERE username = %s AND password = %s", (username, password))
    user = cursor.fetchone()

    # Jika akun tidak ditemukan di database, tolak akses login
    if not user:
        cursor.close()
        conn.close()
        return jsonify({"message": "Akun belum terdaftar atau password salah!"}), 401

    user_id = user['id']

    # --- LOGIKA WINSTREAK LOGIN ---
    cursor.execute("""
        SELECT current_streak, max_streak, last_login_date, 
               DATEDIFF(CURDATE(), last_login_date) AS diff_days 
        FROM user_streaks WHERE user_id = %s
    """, (user_id,))
    streak = cursor.fetchone()

    current_streak = streak['current_streak'] if streak else 0
    max_streak = streak['max_streak'] if streak else 0
    diff_days = streak['diff_days'] if (streak and streak['diff_days'] is not None) else None

    # Update Streak berdasarkan jarak hari login
    if diff_days is None or diff_days > 1:
        current_streak = 1
    elif diff_days == 1:
        current_streak += 1

    if current_streak > max_streak:
        max_streak = current_streak

    # Simpan/Update perubahan streak di database
    cursor.execute("""
        UPDATE user_streaks 
        SET current_streak = %s, max_streak = %s, last_login_date = CURDATE() 
        WHERE user_id = %s
    """, (current_streak, max_streak, user_id))
    conn.commit()

    cursor.close()
    conn.close()

    return jsonify({
        "message": "Login Berhasil!",
        "user_id": user_id,
        "username": user['username'],
        "streak": {
            "current_streak": current_streak,
            "max_streak": max_streak
        }
    }), 200

if __name__ == '__main__':
    # Server Flask berjalan di port 5000
    app.run(host='0.0.0.0', port=5000, debug=True)