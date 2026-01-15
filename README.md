# NEBULA SQL SERVER

```
    _   _ _____ ____  _   _ _        _
   | \ | | ____| __ )| | | | |      / \
   |  \| |  _| |  _ \| | | | |     / _ \
   | |\  | |___| |_) | |_| | |___ / ___ \
   |_| \_|_____|____/ \___/|_____/_/   \_\

   UNLIMITED EDITION - BEYOND GOD-TIER
```

## Overview

Nebula SQL Server is the ultimate Microsoft SQL Server deployment system featuring:

- **Cosmic-themed installer** with animated terminal graphics
- **Transcendent upgrade system** with zero-downtime capabilities
- **Full CLI management tool** for complete server control
- **Docker Compose stack** for production deployments
- **Monitoring integrations** with Prometheus & Grafana

---

## Primary Color Palette

| Color | Name | HEX | RGB | Usage |
|-------|------|-----|-----|-------|
| ![#00E5FF](https://via.placeholder.com/15/00E5FF/000000?text=+) | Nebula Cyan | `#00E5FF` | `0, 229, 255` | Primary accent, highlights, energy |
| ![#A855F7](https://via.placeholder.com/15/A855F7/000000?text=+) | Cosmic Purple | `#A855F7` | `168, 85, 247` | Gradients, depth, secondary accent |
| ![#FF1493](https://via.placeholder.com/15/FF1493/000000?text=+) | Stellar Pink | `#FF1493` | `255, 20, 147` | Vibrancy, emphasis, gradients |
| ![#000000](https://via.placeholder.com/15/000000/000000?text=+) | Void Black | `#000000` | `0, 0, 0` | Backgrounds, contrast, foundation |

### Gradient Specification

```css
/* Nebula Gradient - Core Visual Identity */
.nebula-gradient {
  background: linear-gradient(
    90deg,
    #00E5FF 0%,      /* Cyan - START */
    #A855F7 50%,     /* Purple - MIDPOINT */
    #FF1493 100%     /* Pink - END */
  );
}
```

---

## Quick Start

### Installation

```bash
# Make scripts executable
chmod +x install.sh upgrade.sh nebula-cli.sh

# Run the installer
./install.sh
```

### Using Docker Compose

```bash
# Start the basic stack
docker-compose up -d

# Start with monitoring tools
docker-compose --profile monitoring up -d

# Start with database management UI
docker-compose --profile tools up -d

# Start everything
docker-compose --profile monitoring --profile tools up -d
```

---

## CLI Commands

The `nebula-cli.sh` provides complete management capabilities:

### Server Management

```bash
./nebula-cli.sh status          # Show server status
./nebula-cli.sh start           # Start container
./nebula-cli.sh stop            # Stop container
./nebula-cli.sh restart         # Restart container
./nebula-cli.sh logs [n]        # Show last n log lines
./nebula-cli.sh stats           # Resource usage
./nebula-cli.sh shell           # Open bash in container
```

### Database Operations

```bash
./nebula-cli.sh connect         # Interactive SQL session
./nebula-cli.sh query "SQL"     # Execute SQL query
./nebula-cli.sh databases       # List all databases
./nebula-cli.sh connections     # Active connections
./nebula-cli.sh create <name>   # Create database
./nebula-cli.sh drop <name>     # Drop database
```

### Backup & Restore

```bash
./nebula-cli.sh backup          # Backup all databases
./nebula-cli.sh backup mydb     # Backup specific database
./nebula-cli.sh restore file.bak mydb  # Restore backup
```

---

## Upgrade System

The transcendent upgrade system provides safe, automated upgrades:

```bash
# Upgrade to latest version
./upgrade.sh 2022-latest

# Upgrade to specific version
./upgrade.sh 2019-CU25-ubuntu-20.04
```

### Upgrade Process

1. **Pre-upgrade check** - Validates current state
2. **Cosmic backup** - Full backup of all databases
3. **Stasis mode** - Graceful container shutdown
4. **Stellar core download** - Pull new image
5. **Quantum reconstruction** - Create upgraded container
6. **Integrity verification** - Validate upgrade success

---

## Configuration

### Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `SQL_TAG` | `2022-latest` | SQL Server image tag |
| `SA_PASSWORD` | Auto-generated | SA password |
| `SQL_PORT` | `1433` | Host port mapping |
| `CONTAINER_NAME` | `nebula-sql` | Container name |
| `MEMORY_LIMIT` | `2048` | Memory limit (MB) |

### Configuration File

Edit `nebula-config.yaml` for advanced configuration:

```yaml
sql_server:
  edition: "Developer"
  memory:
    limit_mb: 4096

storage:
  base_dir: "/var/nebula"

security:
  tls:
    enabled: true
```

---

## File Structure

```
nebula-sql-server/
├── install.sh              # Main installer with cosmic animations
├── upgrade.sh              # Transcendent upgrade system
├── nebula-cli.sh           # Command-line interface
├── nebula-config.yaml      # Configuration file
├── docker-compose.yml      # Full deployment stack
├── Dockerfile              # Base image definition
└── README.md               # This file
```

---

## Docker Compose Services

| Service | Port | Profile | Description |
|---------|------|---------|-------------|
| `nebula-sql` | 1433 | default | SQL Server instance |
| `nebula-adminer` | 8080 | tools | Web-based DB manager |
| `nebula-cloudbeaver` | 8978 | tools | Enterprise DB manager |
| `nebula-prometheus` | 9090 | monitoring | Metrics collection |
| `nebula-grafana` | 3000 | monitoring | Metrics visualization |

---

## Connection Information

After installation, connect using:

| Property | Value |
|----------|-------|
| Server | `localhost,1433` |
| Username | `sa` |
| Password | See `/var/nebula/.nebula-credentials` |

### Connection Strings

**ADO.NET:**
```
Server=localhost,1433;Database=master;User Id=sa;Password=YOUR_PASSWORD;TrustServerCertificate=true;
```

**JDBC:**
```
jdbc:sqlserver://localhost:1433;databaseName=master;user=sa;password=YOUR_PASSWORD;trustServerCertificate=true;
```

**ODBC:**
```
Driver={ODBC Driver 18 for SQL Server};Server=localhost,1433;Database=master;Uid=sa;Pwd=YOUR_PASSWORD;TrustServerCertificate=yes;
```

---

## Power Levels

```
Standard    ████░░░░░░░░░░░░░░░░  20%
Enterprise  ████████░░░░░░░░░░░░  40%
God-Tier    ████████████░░░░░░░░  60%
Godlike     ████████████████░░░░  80%
UNLIMITED   ████████████████████ 100%  <-- YOU ARE HERE
```

---

## License

UNLIMITED EDITION - No limits. No restrictions. Pure cosmic power.

---

```
    ★ · ✧ · ★ · ✧ · ★
    NEBULA SQL SERVER
    Beyond God-Tier
    ★ · ✧ · ★ · ✧ · ★
```
