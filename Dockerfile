# 1. Menggunakan OS Linux ringan
FROM python:3.11-slim

# ⚠️ PERBAIKAN: Membuka gembok akses pengguna dari level sistem operasi
ENV GATEWAY_ALLOW_ALL_USERS="true"

# ⚠️ MEMAKSA LOG MUNCUL LANGSUNG SECARA REAL-TIME
ENV PYTHONUNBUFFERED=1

# 2. Menginstal alat pengunduh
RUN apt-get update && apt-get install -y git curl

# 3. Mengunduh inti Hermes Agent resmi
RUN git clone https://github.com/NousResearch/hermes-agent.git /app
WORKDIR /app

# 4. Menginstal semua kebutuhan sistem
RUN pip install -e .

# 5. Memasukkan file konfigurasi kita
COPY config.yaml /app/config.yaml

# 6. ⚠️ TRIK ANTI-LOCK & FULL DEBUGGING
RUN echo '#!/bin/bash\n\
set -x\n\
python3 -m http.server 7860 &\n\
\n\
echo "📁 [DEBUG] Menyiapkan folder konfigurasi..."\n\
mkdir -p ~/.hermes\n\
cp /app/config.yaml ~/.hermes/config.yaml\n\
\n\
echo "🤖 [DEBUG] Menyalakan Gateway Hermes..."\n\
hermes --dev gateway run\n\
' > /app/start.sh

# 7. Berikan izin eksekusi skrip
RUN chmod +x /app/start.sh

# 8. Buka port wajib Hugging Face
EXPOSE 7860

# 9. Eksekusi skrip utama
CMD ["/app/start.sh"]
