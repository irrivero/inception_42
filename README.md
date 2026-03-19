# Inception 42

> A Docker-based infrastructure project built for 42 School — deploying a small but complete web stack using custom containers, no pre-built images.

---

## Overview

Inception sets up a multi-container infrastructure using **Docker Compose**, where each service runs in its own container built from scratch on **Debian Bullseye**. The stack serves a WordPress site over HTTPS, backed by MariaDB, proxied through Nginx.

```
Browser (HTTPS:443)
       │
       ▼
    [ Nginx ]  ──── TLS termination, reverse proxy
       │
       ▼
  [ WordPress ]  ── PHP-FPM 7.4, WP-CLI setup
       │
       ▼
   [ MariaDB ]  ──── Database
```

All containers share a private Docker network (`inception`) and communicate by service name. Data is persisted via named volumes mounted to the host.

---

## Stack

| Service   | Base Image      | Port | Role                        |
|-----------|-----------------|------|-----------------------------|
| Nginx     | debian:bullseye | 443  | TLS reverse proxy           |
| WordPress | debian:bullseye | 9000 | PHP-FPM app server          |
| MariaDB   | debian:bullseye | 3306 | Relational database         |

- **TLS**: Self-signed certificate (TLSv1.2 / TLSv1.3 only)
- **WordPress**: Installed via WP-CLI on first boot
- **MariaDB**: Initialized via shell script with env-injected credentials

---

## Project Structure

```
inception_42/
├── Makefile
├── README.md
├── .env.example
├── .gitignore
└── srcs/
    ├── docker-compose.yml
    └── requirements/
        ├── nginx/
        │   ├── Dockerfile
        │   └── conf/
        │       └── nginx.conf
        ├── mariadb/
        │   ├── Dockerfile
        │   ├── conf/
        │   │   └── 50-server.cnf
        │   └── tools/
        │       └── mariadb.sh
        └── wordpress/
            ├── Dockerfile
            ├── conf/
            │   └── www.conf
            └── tools/
                └── wordpress.sh
```

---

## Setup

### 1. Clone the repo

```bash
git clone https://github.com/irrivero/inception_42.git
cd inception_42
```

### 2. Configure environment variables

```bash
cp .env.example .env
```

Edit `.env` with your credentials — see [Environment Variables](#environment-variables) below.

### 3. Create data volumes

```bash
make create_vol
```

### 4. Build and run

```bash
make
```

This runs `docker compose up --build -d`. On first boot, WordPress installs itself automatically via WP-CLI.

### 5. Access the site

Add this to your `/etc/hosts`:

```
127.0.0.1   <your_domain>
```

Then open `https://<your_domain>` in your browser. Accept the self-signed certificate warning.

---

## Environment Variables

Copy `.env.example` to `.env` and fill in the values:

```env
# Domain
DOMAIN_NAME=yourlogin.42.fr

# Volumes path (absolute path on host)
VOLUMES=/home/yourlogin/data

# MariaDB
MYSQL_DATABASE=wordpress
MYSQL_USER=wpuser
MYSQL_PASSWORD=yourpassword
MYSQL_ROOT_PASSWORD=yourrootpassword

# WordPress admin
ADMIN_USER=admin
ADMIN_PASSWORD=adminpassword
ADMIN_EMAIL=admin@example.com

# WordPress regular user
WP_USER=user
WP_PASSWORD=userpassword
WP_EMAIL=user@example.com
```

> ⚠️ Never commit your `.env` file. It is listed in `.gitignore`.

---

## Makefile Commands

| Command           | Description                                      |
|-------------------|--------------------------------------------------|
| `make`            | Build and start all containers (detached)        |
| `make down`       | Stop and remove containers                       |
| `make re`         | Restart the stack                                |
| `make create_vol` | Create host directories for volumes              |
| `make rm_vol`     | Delete volume data from host                     |
| `make clean_docker` | Remove all containers, images, volumes, networks |
| `make exec_nginx` | Open a shell in the nginx container              |
| `make exec_mariadb` | Open a shell in the mariadb container          |
| `make logsn`      | Show nginx logs                                  |
| `make logsm`      | Show mariadb logs                                |
| `make prune`      | Docker system prune (removes everything unused)  |

---

## How It Works

### Nginx
Built from Debian, installs nginx and generates a self-signed TLS certificate at build time with `openssl`. Only port 443 is exposed. PHP requests are forwarded to the `wordpress` container via FastCGI (`fastcgi_pass wordpress:9000`).

### WordPress
Built from Debian with PHP-FPM 7.4. On first start, `wordpress.sh` uses WP-CLI to download WordPress, configure `wp-config.php`, run the install, and create a second non-admin user. PHP-FPM listens on port 9000 and serves requests from Nginx.

### MariaDB
Built from Debian with `mariadb-server`. `mariadb.sh` initializes the database, creates the user, sets the root password, and flushes privileges. The database is exposed only internally on the Docker network.

---

## Notes

- No pre-built service images (no `nginx:latest`, no `wordpress:latest`) — all built from `debian:bullseye` as per 42 School requirements.
- Containers restart automatically (`restart: always`).
- WordPress depends on MariaDB being ready; a `sleep` in `wordpress.sh` handles startup ordering.

---

## Author

**Irene Rivero** — [42 Berlin]