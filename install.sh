#!/bin/bash
#===============================================================================
#
#    _   _ _____ ____  _   _ _        _
#   | \ | | ____| __ )| | | | |      / \
#   |  \| |  _| |  _ \| | | | |     / _ \
#   | |\  | |___| |_) | |_| | |___ / ___ \
#   |_| \_|_____|____/ \___/|_____/_/   \_\
#
#   NEBULA SQL SERVER INSTALLER
#   UNLIMITED EDITION - BEYOND GOD-TIER
#
#===============================================================================

set -e

# ===== NEBULA COLOR PALETTE =====
# Nebula Cyan: #00E5FF
CYAN='\033[38;2;0;229;255m'
# Cosmic Purple: #A855F7
PURPLE='\033[38;2;168;85;247m'
# Stellar Pink: #FF1493
PINK='\033[38;2;255;20;147m'
# Void Black background
BG_BLACK='\033[48;2;0;0;0m'
# Bold
BOLD='\033[1m'
# Reset
NC='\033[0m'

# Gradient colors for animations
GRAD1='\033[38;2;0;229;255m'    # Cyan
GRAD2='\033[38;2;84;157;251m'   # Cyan-Purple
GRAD3='\033[38;2;168;85;247m'   # Purple
GRAD4='\033[38;2;211;52;197m'   # Purple-Pink
GRAD5='\033[38;2;255;20;147m'   # Pink

# ===== CONFIGURATION =====
NEBULA_VERSION="UNLIMITED"
SQL_SERVER_TAG="${SQL_TAG:-2022-latest}"
CONTAINER_NAME="${CONTAINER_NAME:-nebula-sql}"
SA_PASSWORD="${SA_PASSWORD:-$(openssl rand -base64 32)}"
SQL_PORT="${SQL_PORT:-1433}"
NEBULA_DATA_DIR="${NEBULA_DATA_DIR:-/var/nebula/data}"
NEBULA_LOG_DIR="${NEBULA_LOG_DIR:-/var/nebula/logs}"
NEBULA_BACKUP_DIR="${NEBULA_BACKUP_DIR:-/var/nebula/backups}"

# ===== NEBULA ASCII ART =====
print_nebula_banner() {
    clear
    echo -e "${BG_BLACK}"
    echo ""
    echo -e "${GRAD1}    ███╗   ██╗${GRAD2}███████╗${GRAD3}██████╗ ${GRAD4}██╗   ██╗${GRAD5}██╗      █████╗ ${NC}"
    echo -e "${GRAD1}    ████╗  ██║${GRAD2}██╔════╝${GRAD3}██╔══██╗${GRAD4}██║   ██║${GRAD5}██║     ██╔══██╗${NC}"
    echo -e "${GRAD1}    ██╔██╗ ██║${GRAD2}█████╗  ${GRAD3}██████╔╝${GRAD4}██║   ██║${GRAD5}██║     ███████║${NC}"
    echo -e "${GRAD1}    ██║╚██╗██║${GRAD2}██╔══╝  ${GRAD3}██╔══██╗${GRAD4}██║   ██║${GRAD5}██║     ██╔══██║${NC}"
    echo -e "${GRAD1}    ██║ ╚████║${GRAD2}███████╗${GRAD3}██████╔╝${GRAD4}╚██████╔╝${GRAD5}███████╗██║  ██║${NC}"
    echo -e "${GRAD1}    ╚═╝  ╚═══╝${GRAD2}╚══════╝${GRAD3}╚═════╝ ${GRAD4} ╚═════╝ ${GRAD5}╚══════╝╚═╝  ╚═╝${NC}"
    echo ""
    echo -e "${PURPLE}    ╔══════════════════════════════════════════════════════════╗${NC}"
    echo -e "${PURPLE}    ║${NC}  ${CYAN}${BOLD}SQL SERVER INSTALLER${NC}  ${PINK}★${NC} ${BOLD}UNLIMITED EDITION${NC} ${PINK}★${NC}  ${PURPLE}║${NC}"
    echo -e "${PURPLE}    ║${NC}            ${GRAD3}BEYOND GOD-TIER PERFORMANCE${NC}               ${PURPLE}║${NC}"
    echo -e "${PURPLE}    ╚══════════════════════════════════════════════════════════╝${NC}"
    echo ""
}

# ===== COSMIC SPINNER =====
cosmic_spinner() {
    local pid=$1
    local message=$2
    local frames=("${CYAN}◐${NC}" "${PURPLE}◓${NC}" "${PINK}◑${NC}" "${PURPLE}◒${NC}")
    local i=0

    while kill -0 $pid 2>/dev/null; do
        printf "\r  ${frames[$i]} ${message}"
        i=$(( (i + 1) % 4 ))
        sleep 0.15
    done
    printf "\r  ${CYAN}✓${NC} ${message}${NC}\n"
}

# ===== PROGRESS BAR =====
nebula_progress() {
    local current=$1
    local total=$2
    local message=$3
    local width=40
    local percentage=$((current * 100 / total))
    local filled=$((current * width / total))
    local empty=$((width - filled))

    # Create gradient progress bar
    local bar=""
    for ((i=0; i<filled; i++)); do
        if [ $i -lt $((width/3)) ]; then
            bar="${bar}${CYAN}█${NC}"
        elif [ $i -lt $((width*2/3)) ]; then
            bar="${bar}${PURPLE}█${NC}"
        else
            bar="${bar}${PINK}█${NC}"
        fi
    done
    for ((i=0; i<empty; i++)); do
        bar="${bar}${PURPLE}░${NC}"
    done

    printf "\r  [${bar}] ${CYAN}${percentage}%%${NC} ${message}"
}

# ===== STELLAR DIVIDER =====
print_divider() {
    echo -e "${PURPLE}  ════════════════════════════════════════════════════════════${NC}"
}

# ===== STATUS MESSAGES =====
nebula_info() {
    echo -e "  ${CYAN}◆${NC} $1"
}

nebula_success() {
    echo -e "  ${CYAN}✓${NC} ${BOLD}$1${NC}"
}

nebula_warn() {
    echo -e "  ${PINK}⚠${NC} $1"
}

nebula_error() {
    echo -e "  ${PINK}✗${NC} $1"
}

nebula_step() {
    echo ""
    echo -e "  ${PURPLE}┌─${NC} ${BOLD}${CYAN}$1${NC}"
    echo -e "  ${PURPLE}│${NC}"
}

nebula_substep() {
    echo -e "  ${PURPLE}│${NC}  ${GRAD3}→${NC} $1"
}

nebula_end_step() {
    echo -e "  ${PURPLE}└─${NC} ${CYAN}Done${NC}"
}

# ===== SYSTEM CHECK =====
check_requirements() {
    nebula_step "CHECKING SYSTEM REQUIREMENTS"

    local checks=0
    local total=5

    # Check Docker
    nebula_substep "Checking Docker installation..."
    if command -v docker &> /dev/null; then
        nebula_substep "${CYAN}Docker found:${NC} $(docker --version)"
        ((checks++))
    else
        nebula_error "Docker not found! Please install Docker first."
        exit 1
    fi
    nebula_progress $checks $total "System checks"

    # Check Docker Compose
    nebula_substep "Checking Docker Compose..."
    if command -v docker-compose &> /dev/null || docker compose version &> /dev/null; then
        nebula_substep "${CYAN}Docker Compose found${NC}"
        ((checks++))
    else
        nebula_warn "Docker Compose not found - some features may be limited"
        ((checks++))
    fi
    nebula_progress $checks $total "System checks"

    # Check available memory
    nebula_substep "Checking available memory..."
    local mem_total=$(free -m | awk '/^Mem:/{print $2}')
    if [ "$mem_total" -ge 2048 ]; then
        nebula_substep "${CYAN}Memory:${NC} ${mem_total}MB available (minimum 2GB required)"
        ((checks++))
    else
        nebula_warn "Low memory: ${mem_total}MB (2GB recommended)"
        ((checks++))
    fi
    nebula_progress $checks $total "System checks"

    # Check disk space
    nebula_substep "Checking disk space..."
    local disk_avail=$(df -BG / | awk 'NR==2{print $4}' | tr -d 'G')
    if [ "$disk_avail" -ge 10 ]; then
        nebula_substep "${CYAN}Disk space:${NC} ${disk_avail}GB available"
        ((checks++))
    else
        nebula_warn "Low disk space: ${disk_avail}GB (10GB recommended)"
        ((checks++))
    fi
    nebula_progress $checks $total "System checks"

    # Check network
    nebula_substep "Checking network connectivity..."
    if ping -c 1 mcr.microsoft.com &> /dev/null; then
        nebula_substep "${CYAN}Network:${NC} Connected to Microsoft Container Registry"
        ((checks++))
    else
        nebula_warn "Cannot reach Microsoft Container Registry"
        ((checks++))
    fi
    nebula_progress $checks $total "System checks"
    echo ""

    nebula_end_step
}

# ===== CREATE DIRECTORIES =====
setup_directories() {
    nebula_step "CREATING NEBULA DIRECTORIES"

    nebula_substep "Creating data directory: ${CYAN}${NEBULA_DATA_DIR}${NC}"
    mkdir -p "$NEBULA_DATA_DIR"

    nebula_substep "Creating log directory: ${CYAN}${NEBULA_LOG_DIR}${NC}"
    mkdir -p "$NEBULA_LOG_DIR"

    nebula_substep "Creating backup directory: ${CYAN}${NEBULA_BACKUP_DIR}${NC}"
    mkdir -p "$NEBULA_BACKUP_DIR"

    # Set permissions
    nebula_substep "Setting permissions..."
    chmod 777 "$NEBULA_DATA_DIR" "$NEBULA_LOG_DIR" "$NEBULA_BACKUP_DIR"

    nebula_end_step
}

# ===== PULL IMAGE =====
pull_sql_image() {
    nebula_step "DOWNLOADING SQL SERVER IMAGE"

    local image="mcr.microsoft.com/mssql/server:${SQL_SERVER_TAG}"
    nebula_substep "Image: ${CYAN}${image}${NC}"

    echo ""
    docker pull "$image" 2>&1 | while read line; do
        if [[ $line == *"Pull complete"* ]] || [[ $line == *"Downloading"* ]] || [[ $line == *"Extracting"* ]]; then
            echo -e "  ${PURPLE}│${NC}  ${GRAD3}${line}${NC}"
        fi
    done

    nebula_end_step
}

# ===== CREATE CONTAINER =====
create_container() {
    nebula_step "LAUNCHING NEBULA SQL SERVER"

    nebula_substep "Container name: ${CYAN}${CONTAINER_NAME}${NC}"
    nebula_substep "SQL Port: ${CYAN}${SQL_PORT}${NC}"
    nebula_substep "SQL Server Version: ${CYAN}${SQL_SERVER_TAG}${NC}"

    # Stop existing container if running
    if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
        nebula_substep "Stopping existing container..."
        docker stop "$CONTAINER_NAME" &>/dev/null || true
        docker rm "$CONTAINER_NAME" &>/dev/null || true
    fi

    nebula_substep "Starting container..."

    docker run -d \
        --name "$CONTAINER_NAME" \
        --hostname "$CONTAINER_NAME" \
        -e "ACCEPT_EULA=Y" \
        -e "MSSQL_SA_PASSWORD=${SA_PASSWORD}" \
        -e "MSSQL_PID=Developer" \
        -e "MSSQL_AGENT_ENABLED=true" \
        -e "MSSQL_MEMORY_LIMIT_MB=2048" \
        -p "${SQL_PORT}:1433" \
        -v "${NEBULA_DATA_DIR}:/var/opt/mssql/data" \
        -v "${NEBULA_LOG_DIR}:/var/opt/mssql/log" \
        -v "${NEBULA_BACKUP_DIR}:/var/opt/mssql/backup" \
        --restart unless-stopped \
        "mcr.microsoft.com/mssql/server:${SQL_SERVER_TAG}" &>/dev/null

    nebula_substep "Waiting for SQL Server to initialize..."

    local max_attempts=30
    local attempt=1
    while [ $attempt -le $max_attempts ]; do
        nebula_progress $attempt $max_attempts "Initializing SQL Server"

        if docker exec "$CONTAINER_NAME" /opt/mssql-tools*/bin/sqlcmd \
            -S localhost -U sa -P "$SA_PASSWORD" \
            -Q "SELECT 1" &>/dev/null 2>&1; then
            echo ""
            nebula_substep "${CYAN}SQL Server is ready!${NC}"
            break
        fi

        sleep 2
        ((attempt++))
    done
    echo ""

    nebula_end_step
}

# ===== SAVE CREDENTIALS =====
save_credentials() {
    nebula_step "SAVING NEBULA CREDENTIALS"

    local cred_file="/var/nebula/.nebula-credentials"
    mkdir -p /var/nebula

    cat > "$cred_file" << EOF
# ═══════════════════════════════════════════════════════════════
#  NEBULA SQL SERVER CREDENTIALS
#  Generated: $(date)
#  Version: ${NEBULA_VERSION}
# ═══════════════════════════════════════════════════════════════

NEBULA_CONTAINER=${CONTAINER_NAME}
NEBULA_PORT=${SQL_PORT}
NEBULA_SA_PASSWORD=${SA_PASSWORD}
NEBULA_VERSION=${SQL_SERVER_TAG}
NEBULA_DATA_DIR=${NEBULA_DATA_DIR}
NEBULA_LOG_DIR=${NEBULA_LOG_DIR}
NEBULA_BACKUP_DIR=${NEBULA_BACKUP_DIR}
EOF

    chmod 600 "$cred_file"

    nebula_substep "Credentials saved to: ${CYAN}${cred_file}${NC}"
    nebula_end_step
}

# ===== PRINT CONNECTION INFO =====
print_connection_info() {
    echo ""
    echo -e "${PURPLE}  ╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${PURPLE}  ║${NC}                                                              ${PURPLE}║${NC}"
    echo -e "${PURPLE}  ║${NC}  ${CYAN}${BOLD}★ NEBULA SQL SERVER SUCCESSFULLY DEPLOYED ★${NC}               ${PURPLE}║${NC}"
    echo -e "${PURPLE}  ║${NC}                                                              ${PURPLE}║${NC}"
    echo -e "${PURPLE}  ╠══════════════════════════════════════════════════════════════╣${NC}"
    echo -e "${PURPLE}  ║${NC}                                                              ${PURPLE}║${NC}"
    echo -e "${PURPLE}  ║${NC}  ${GRAD3}CONNECTION DETAILS:${NC}                                        ${PURPLE}║${NC}"
    echo -e "${PURPLE}  ║${NC}                                                              ${PURPLE}║${NC}"
    echo -e "${PURPLE}  ║${NC}  ${CYAN}Server:${NC}    localhost,${SQL_PORT}                              ${PURPLE}║${NC}"
    echo -e "${PURPLE}  ║${NC}  ${CYAN}Username:${NC}  sa                                                ${PURPLE}║${NC}"
    echo -e "${PURPLE}  ║${NC}  ${CYAN}Password:${NC}  ${PINK}(saved to /var/nebula/.nebula-credentials)${NC}      ${PURPLE}║${NC}"
    echo -e "${PURPLE}  ║${NC}                                                              ${PURPLE}║${NC}"
    echo -e "${PURPLE}  ╠══════════════════════════════════════════════════════════════╣${NC}"
    echo -e "${PURPLE}  ║${NC}                                                              ${PURPLE}║${NC}"
    echo -e "${PURPLE}  ║${NC}  ${GRAD3}QUICK COMMANDS:${NC}                                             ${PURPLE}║${NC}"
    echo -e "${PURPLE}  ║${NC}                                                              ${PURPLE}║${NC}"
    echo -e "${PURPLE}  ║${NC}  ${CYAN}Connect:${NC}   ./nebula-cli.sh connect                         ${PURPLE}║${NC}"
    echo -e "${PURPLE}  ║${NC}  ${CYAN}Status:${NC}    ./nebula-cli.sh status                          ${PURPLE}║${NC}"
    echo -e "${PURPLE}  ║${NC}  ${CYAN}Upgrade:${NC}   ./upgrade.sh                                    ${PURPLE}║${NC}"
    echo -e "${PURPLE}  ║${NC}  ${CYAN}Backup:${NC}    ./nebula-cli.sh backup                          ${PURPLE}║${NC}"
    echo -e "${PURPLE}  ║${NC}                                                              ${PURPLE}║${NC}"
    echo -e "${PURPLE}  ╚══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
}

# ===== COSMIC CELEBRATION =====
celebrate() {
    echo ""
    local frames=(
        "${CYAN}    ✦${NC} ${PURPLE}·${NC} ${PINK}✧${NC} ${CYAN}·${NC} ${PURPLE}✦${NC}"
        "${PURPLE}    ✧${NC} ${PINK}·${NC} ${CYAN}✦${NC} ${PURPLE}·${NC} ${PINK}✧${NC}"
        "${PINK}    ✦${NC} ${CYAN}·${NC} ${PURPLE}✧${NC} ${PINK}·${NC} ${CYAN}✦${NC}"
    )

    for i in {1..6}; do
        for frame in "${frames[@]}"; do
            printf "\r${frame} ${BOLD}INSTALLATION COMPLETE${NC} ${frame}"
            sleep 0.1
        done
    done
    echo ""
    echo ""
}

# ===== MAIN INSTALLATION =====
main() {
    print_nebula_banner

    sleep 1

    check_requirements
    setup_directories
    pull_sql_image
    create_container
    save_credentials

    print_connection_info
    celebrate
}

# Run if executed directly
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi
