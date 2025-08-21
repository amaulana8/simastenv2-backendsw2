# Setel variabel lingkungan di terminal
export UID=$(id -u)
export GID=$(id -g)

# Jalankan docker-compose up
docker-compose -f docker-compose-dev.yml up -d --build
```docker-compose` akan secara otomatis menggunakan variabel `UID` dan `GID` dari shell Anda.

---

#### Menggunakan Docker Swarm

Jika Anda mendeploy ke Docker Swarm, Anda harus membangun *image* secara terpisah sebelum *deploy*. Lakukan langkah-langkah berikut:

1.  **Bangun Image dengan UID yang Benar:**

    ```bash
    docker build -f Dockerfile-dev --build-arg UID=$(id -u) --build-arg GID=$(id -g) -t myapp:dev .
    ```
    Perintah ini akan mengambil UID dan GID dari pengguna yang saat ini masuk (`id -u` dan `id -g`) dan meneruskannya ke Dockerfile.

2.  **Deploy Stack:**
    Setelah *image* berhasil dibangun, *deploy* *stack* Anda seperti biasa. Swarm akan menggunakan *image* yang sudah Anda bangun dan tag.
    ```bash
    docker stack deploy -c docker-compose-dev.yml php-caddy-dev-stack
    ```

Dengan mengikuti salah satu langkah di atas, Dockerfile akan membuat pengguna dengan UID yang unik untuk host Anda, sehingga menghindari konflik.
