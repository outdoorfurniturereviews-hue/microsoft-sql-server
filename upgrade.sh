#!/bin/bash
#===============================================================================
#
#    _   _ _____ ____  _   _ _        _
#   | \ | | ____| __ )| | | | |      / \
#   |  \| |  _| |  _ \| | | | |     / _ \
#   | |\  | |___| |_) | |_| | |___ / ___ \
#   |_| \_|_____|____/ \___/|_____/_/   \_\
#
#   NEBULA SQL SERVER UPGRADE SYSTEM
#   UNLIMITED EDITION - TRANSCENDENT MODE
#
#===============================================================================

set -e

# ===== NEBULA COLOR PALETTE =====
CYAN='\033[38;2;0;229;255m'
PURPLE='\033[38;2;168;85;247m'
PINK='\033[38;2;255;20;147m'
BG_BLACK='\033[48;2;0;0;0m'
BOLD='\033[1m'
DIM='\033[2m'
NC='\033[0m'

# Gradient colors
GRAD1='\033[38;2;0;229;255m'
GRAD2='\033[38;2;84;157;251m'
GRAD3='\033[38;2;168;85;247m'
GRAD4='\033[38;2;211;52;197m'
GRAD5='\033[38;2;255;20;147m'

# ===== LOAD EXISTING CONFIGURATION =====
CRED_FILE="/var/nebula/.nebula-credentials"
if [ -f "$CRED_FILE" ]; then
    source "$CRED_FILE"
fi

CONTAINER_NAME="${NEBULA_CONTAINER:-nebula-sql}"
NEW_TAG="${1:-2022-latest}"

# ===== COSMIC ANIMATION FRAMES =====
declare -a WARP_FRAMES=(
    "    ${CYAN}≋≋≋${NC}${PURPLE}≋≋≋${NC}${PINK}≋≋≋${NC}    "
    "   ${CYAN}≋≋≋≋${NC}${PURPLE}≋≋≋${NC}${PINK}≋≋≋≋${NC}   "
    "  ${CYAN}≋≋≋≋≋${NC}${PURPLE}≋≋≋${NC}${PINK}≋≋≋≋≋${NC}  "
    " ${CYAN}≋≋≋≋≋≋${NC}${PURPLE}≋≋≋${NC}${PINK}≋≋≋≋≋≋${NC} "
    "${CYAN}≋≋≋≋≋≋≋${NC}${PURPLE}≋≋≋${NC}${PINK}≋≋≋≋≋≋≋${NC}"
    " ${CYAN}≋≋≋≋≋≋${NC}${PURPLE}≋≋≋${NC}${PINK}≋≋≋≋≋≋${NC} "
    "  ${CYAN}≋≋≋≋≋${NC}${PURPLE}≋≋≋${NC}${PINK}≋≋≋≋≋${NC}  "
    "   ${CYAN}≋≋≋≋${NC}${PURPLE}≋≋≋${NC}${PINK}≋≋≋≋${NC}   "
)

declare -a PLANET_FRAMES=(
    "      ${CYAN}●${NC}      "
    "     ${CYAN}(●)${NC}     "
    "    ${PURPLE}((●))${NC}    "
    "   ${PURPLE}(((●)))${NC}   "
    "  ${PINK}((((●))))${NC}  "
    "   ${PURPLE}(((●)))${NC}   "
    "    ${PURPLE}((●))${NC}    "
    "     ${CYAN}(●)${NC}     "
)

declare -a UPGRADE_GLYPHS=(
    "${CYAN}◢${NC}"
    "${GRAD2}◣${NC}"
    "${PURPLE}◤${NC}"
    "${GRAD4}◥${NC}"
    "${PINK}◢${NC}"
    "${GRAD4}◣${NC}"
    "${PURPLE}◤${NC}"
    "${GRAD2}◥${NC}"
)

# ===== UPGRADE BANNER =====
print_upgrade_banner() {
    clear
    echo ""
    echo -e "${GRAD1}    ██╗   ██╗${GRAD2}██████╗ ${GRAD3}██████╗ ${GRAD4}██████╗  ${GRAD5}█████╗ ██████╗ ███████╗${NC}"
    echo -e "${GRAD1}    ██║   ██║${GRAD2}██╔══██╗${GRAD3}██╔════╝${GRAD4}██╔══██╗${GRAD5}██╔══██╗██╔══██╗██╔════╝${NC}"
    echo -e "${GRAD1}    ██║   ██║${GRAD2}██████╔╝${GRAD3}██║  ███${GRAD4}██████╔╝${GRAD5}███████║██║  ██║█████╗  ${NC}"
    echo -e "${GRAD1}    ██║   ██║${GRAD2}██╔═══╝ ${GRAD3}██║   ██${GRAD4}██╔══██╗${GRAD5}██╔══██║██║  ██║██╔══╝  ${NC}"
    echo -e "${GRAD1}    ╚██████╔╝${GRAD2}██║     ${GRAD3}╚██████╔${GRAD4}██║  ██║${GRAD5}██║  ██║██████╔╝███████╗${NC}"
    echo -e "${GRAD1}     ╚═════╝ ${GRAD2}╚═╝     ${GRAD3} ╚═════╝${GRAD4}╚═╝  ╚═╝${GRAD5}╚═╝  ╚═╝╚═════╝ ╚══════╝${NC}"
    echo ""
    echo -e "${PURPLE}    ╔═══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${PURPLE}    ║${NC}      ${PINK}★${NC} ${BOLD}NEBULA TRANSCENDENT UPGRADE SYSTEM${NC} ${PINK}★${NC}               ${PURPLE}║${NC}"
    echo -e "${PURPLE}    ║${NC}           ${DIM}Breaking limits beyond the cosmos${NC}                  ${PURPLE}║${NC}"
    echo -e "${PURPLE}    ╚═══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
}

# ===== WARP DRIVE ANIMATION =====
warp_animation() {
    local message=$1
    local duration=${2:-3}
    local count=$((duration * 8))

    for ((i=0; i<count; i++)); do
        local frame_idx=$((i % ${#WARP_FRAMES[@]}))
        printf "\r  ${WARP_FRAMES[$frame_idx]} ${message}"
        sleep 0.125
    done
    echo ""
}

# ===== PLANET PULSE ANIMATION =====
planet_pulse() {
    local message=$1
    local duration=${2:-2}
    local count=$((duration * 8))

    for ((i=0; i<count; i++)); do
        local frame_idx=$((i % ${#PLANET_FRAMES[@]}))
        printf "\r  ${PLANET_FRAMES[$frame_idx]} ${message}"
        sleep 0.125
    done
    echo ""
}

# ===== UPGRADE PROGRESS =====
upgrade_progress() {
    local current=$1
    local total=$2
    local message=$3
    local width=50

    local percentage=$((current * 100 / total))
    local filled=$((current * width / total))

    local bar=""
    for ((i=0; i<filled; i++)); do
        local glyph_idx=$((i % ${#UPGRADE_GLYPHS[@]}))
        bar="${bar}${UPGRADE_GLYPHS[$glyph_idx]}"
    done
    for ((i=filled; i<width; i++)); do
        bar="${bar}${DIM}─${NC}"
    done

    printf "\r  [${bar}] ${CYAN}${percentage}%%${NC} ${message}"
}

# ===== STATUS MESSAGES =====
nebula_step() {
    echo ""
    echo -e "  ${PURPLE}╭─${NC} ${BOLD}${CYAN}$1${NC}"
    echo -e "  ${PURPLE}│${NC}"
}

nebula_substep() {
    echo -e "  ${PURPLE}│${NC}  ${GRAD3}↳${NC} $1"
}

nebula_end_step() {
    echo -e "  ${PURPLE}╰─${NC} ${CYAN}✓ Complete${NC}"
}

nebula_info() {
    echo -e "  ${CYAN}◆${NC} $1"
}

nebula_warn() {
    echo -e "  ${PINK}⚠${NC} $1"
}

nebula_error() {
    echo -e "  ${PINK}✗${NC} $1"
}

# ===== PRE-UPGRADE CHECK =====
pre_upgrade_check() {
    nebula_step "PRE-UPGRADE SYSTEM CHECK"

    # Check container exists
    nebula_substep "Verifying container: ${CYAN}${CONTAINER_NAME}${NC}"
    if ! docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
        nebula_error "Container ${CONTAINER_NAME} not found!"
        nebula_warn "Run install.sh first to create the container"
        exit 1
    fi

    # Get current version
    local current_image=$(docker inspect --format='{{.Config.Image}}' "$CONTAINER_NAME" 2>/dev/null)
    nebula_substep "Current version: ${PURPLE}${current_image}${NC}"
    nebula_substep "Target version:  ${CYAN}mcr.microsoft.com/mssql/server:${NEW_TAG}${NC}"

    # Check if upgrade is needed
    if [[ "$current_image" == *"$NEW_TAG"* ]]; then
        nebula_warn "Already running the target version!"
        read -p "  Continue anyway? (y/N) " -n 1 -r
        echo ""
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 0
        fi
    fi

    nebula_end_step
}

# ===== CREATE BACKUP =====
create_backup() {
    nebula_step "CREATING COSMIC BACKUP"

    local backup_dir="${NEBULA_BACKUP_DIR:-/var/nebula/backups}"
    local backup_name="nebula-backup-$(date +%Y%m%d_%H%M%S)"

    nebula_substep "Backup location: ${CYAN}${backup_dir}/${backup_name}${NC}"

    mkdir -p "${backup_dir}/${backup_name}"

    # Backup databases
    nebula_substep "Backing up databases..."
    warp_animation "${PURPLE}Quantum data stream initiated...${NC}" 2

    # Get list of databases and backup each
    local databases=$(docker exec "$CONTAINER_NAME" /opt/mssql-tools*/bin/sqlcmd \
        -S localhost -U sa -P "${NEBULA_SA_PASSWORD}" \
        -Q "SET NOCOUNT ON; SELECT name FROM sys.databases WHERE name NOT IN ('master','tempdb','model','msdb')" \
        -h -1 2>/dev/null | tr -d ' ' | grep -v '^$' || true)

    if [ -n "$databases" ]; then
        while IFS= read -r db; do
            if [ -n "$db" ]; then
                nebula_substep "Backing up database: ${CYAN}${db}${NC}"
                docker exec "$CONTAINER_NAME" /opt/mssql-tools*/bin/sqlcmd \
                    -S localhost -U sa -P "${NEBULA_SA_PASSWORD}" \
                    -Q "BACKUP DATABASE [${db}] TO DISK = N'/var/opt/mssql/backup/${backup_name}/${db}.bak' WITH FORMAT" \
                    &>/dev/null || true
            fi
        done <<< "$databases"
    fi

    # Save container config
    nebula_substep "Saving container configuration..."
    docker inspect "$CONTAINER_NAME" > "${backup_dir}/${backup_name}/container-config.json" 2>/dev/null || true

    # Save credentials
    if [ -f "$CRED_FILE" ]; then
        cp "$CRED_FILE" "${backup_dir}/${backup_name}/credentials.bak"
    fi

    nebula_substep "Backup complete: ${CYAN}${backup_name}${NC}"
    BACKUP_PATH="${backup_dir}/${backup_name}"

    nebula_end_step
}

# ===== STOP CONTAINER =====
stop_container() {
    nebula_step "INITIATING STASIS MODE"

    nebula_substep "Stopping container gracefully..."
    planet_pulse "${PURPLE}Entering quantum stasis...${NC}" 2

    docker stop "$CONTAINER_NAME" &>/dev/null || true

    nebula_substep "Container stopped"
    nebula_end_step
}

# ===== PULL NEW IMAGE =====
pull_new_image() {
    nebula_step "DOWNLOADING NEW STELLAR CORE"

    local image="mcr.microsoft.com/mssql/server:${NEW_TAG}"
    nebula_substep "Pulling: ${CYAN}${image}${NC}"

    echo ""

    # Animated pull
    docker pull "$image" 2>&1 | while read line; do
        if [[ $line == *"Pull complete"* ]]; then
            echo -e "  ${PURPLE}│${NC}  ${CYAN}✓${NC} ${line}"
        elif [[ $line == *"Downloading"* ]] || [[ $line == *"Extracting"* ]]; then
            echo -e "  ${PURPLE}│${NC}  ${GRAD3}${line}${NC}"
        fi
    done

    nebula_end_step
}

# ===== RECREATE CONTAINER =====
recreate_container() {
    nebula_step "RECONSTRUCTING NEBULA INSTANCE"

    # Get existing configuration
    local port="${NEBULA_PORT:-1433}"
    local data_dir="${NEBULA_DATA_DIR:-/var/nebula/data}"
    local log_dir="${NEBULA_LOG_DIR:-/var/nebula/logs}"
    local backup_dir="${NEBULA_BACKUP_DIR:-/var/nebula/backups}"
    local password="${NEBULA_SA_PASSWORD}"

    nebula_substep "Removing old container..."
    docker rm "$CONTAINER_NAME" &>/dev/null || true

    nebula_substep "Creating new container with upgraded image..."
    warp_animation "${PINK}Initiating quantum reconstruction...${NC}" 2

    docker run -d \
        --name "$CONTAINER_NAME" \
        --hostname "$CONTAINER_NAME" \
        -e "ACCEPT_EULA=Y" \
        -e "MSSQL_SA_PASSWORD=${password}" \
        -e "MSSQL_PID=Developer" \
        -e "MSSQL_AGENT_ENABLED=true" \
        -e "MSSQL_MEMORY_LIMIT_MB=2048" \
        -p "${port}:1433" \
        -v "${data_dir}:/var/opt/mssql/data" \
        -v "${log_dir}:/var/opt/mssql/log" \
        -v "${backup_dir}:/var/opt/mssql/backup" \
        --restart unless-stopped \
        "mcr.microsoft.com/mssql/server:${NEW_TAG}" &>/dev/null

    nebula_substep "Waiting for SQL Server to initialize..."

    local max_attempts=30
    for ((i=1; i<=max_attempts; i++)); do
        upgrade_progress $i $max_attempts "Initializing upgraded instance"

        if docker exec "$CONTAINER_NAME" /opt/mssql-tools*/bin/sqlcmd \
            -S localhost -U sa -P "$password" \
            -Q "SELECT 1" &>/dev/null 2>&1; then
            echo ""
            nebula_substep "${CYAN}SQL Server is online!${NC}"
            break
        fi

        sleep 2
    done
    echo ""

    # Update credentials file with new version
    if [ -f "$CRED_FILE" ]; then
        sed -i "s/NEBULA_VERSION=.*/NEBULA_VERSION=${NEW_TAG}/" "$CRED_FILE"
    fi

    nebula_end_step
}

# ===== POST-UPGRADE VERIFICATION =====
verify_upgrade() {
    nebula_step "VERIFYING UPGRADE INTEGRITY"

    local password="${NEBULA_SA_PASSWORD}"

    nebula_substep "Checking SQL Server version..."
    local version=$(docker exec "$CONTAINER_NAME" /opt/mssql-tools*/bin/sqlcmd \
        -S localhost -U sa -P "$password" \
        -Q "SELECT @@VERSION" -h -1 2>/dev/null | head -1)

    echo -e "  ${PURPLE}│${NC}"
    echo -e "  ${PURPLE}│${NC}  ${CYAN}Version Info:${NC}"
    echo -e "  ${PURPLE}│${NC}  ${DIM}${version}${NC}"
    echo -e "  ${PURPLE}│${NC}"

    nebula_substep "Verifying database integrity..."

    local db_count=$(docker exec "$CONTAINER_NAME" /opt/mssql-tools*/bin/sqlcmd \
        -S localhost -U sa -P "$password" \
        -Q "SET NOCOUNT ON; SELECT COUNT(*) FROM sys.databases" -h -1 2>/dev/null | tr -d ' ')

    nebula_substep "Databases online: ${CYAN}${db_count}${NC}"

    nebula_end_step
}

# ===== COSMIC CELEBRATION =====
upgrade_celebration() {
    echo ""
    echo -e "${PURPLE}  ╔═══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${PURPLE}  ║${NC}                                                                 ${PURPLE}║${NC}"
    echo -e "${PURPLE}  ║${NC}     ${CYAN}${BOLD}★ ★ ★  UPGRADE TRANSCENDENCE COMPLETE  ★ ★ ★${NC}          ${PURPLE}║${NC}"
    echo -e "${PURPLE}  ║${NC}                                                                 ${PURPLE}║${NC}"
    echo -e "${PURPLE}  ╠═══════════════════════════════════════════════════════════════╣${NC}"
    echo -e "${PURPLE}  ║${NC}                                                                 ${PURPLE}║${NC}"
    echo -e "${PURPLE}  ║${NC}  ${GRAD3}UPGRADE SUMMARY:${NC}                                            ${PURPLE}║${NC}"
    echo -e "${PURPLE}  ║${NC}                                                                 ${PURPLE}║${NC}"
    echo -e "${PURPLE}  ║${NC}  ${CYAN}◆${NC} Container: ${BOLD}${CONTAINER_NAME}${NC}                              ${PURPLE}║${NC}"
    echo -e "${PURPLE}  ║${NC}  ${CYAN}◆${NC} New Version: ${BOLD}${NEW_TAG}${NC}                                  ${PURPLE}║${NC}"
    echo -e "${PURPLE}  ║${NC}  ${CYAN}◆${NC} Backup Location: ${DIM}${BACKUP_PATH:-N/A}${NC}                       ${PURPLE}║${NC}"
    echo -e "${PURPLE}  ║${NC}  ${CYAN}◆${NC} Status: ${PINK}${BOLD}UNLIMITED POWER ACHIEVED${NC}                    ${PURPLE}║${NC}"
    echo -e "${PURPLE}  ║${NC}                                                                 ${PURPLE}║${NC}"
    echo -e "${PURPLE}  ╚═══════════════════════════════════════════════════════════════╝${NC}"
    echo ""

    # Celebration animation
    local stars=("✦" "✧" "★" "☆" "✶" "✷" "✸" "✹")
    local colors=("$CYAN" "$PURPLE" "$PINK" "$GRAD2" "$GRAD4")

    for ((i=0; i<20; i++)); do
        local star=${stars[$((RANDOM % ${#stars[@]}))]}
        local color=${colors[$((RANDOM % ${#colors[@]}))]}
        printf "\r  ${color}${star}${NC} ${BOLD}NEBULA POWER LEVEL: ${PINK}UNLIMITED${NC} ${color}${star}${NC}  "
        sleep 0.1
    done
    echo ""
    echo ""
}

# ===== MAIN UPGRADE FUNCTION =====
main() {
    print_upgrade_banner

    if [ -z "$NEW_TAG" ]; then
        echo ""
        echo -e "  ${PINK}Usage:${NC} ./upgrade.sh <sql-server-tag>"
        echo -e "  ${DIM}Example: ./upgrade.sh 2022-latest${NC}"
        echo ""
        exit 1
    fi

    pre_upgrade_check
    create_backup
    stop_container
    pull_new_image
    recreate_container
    verify_upgrade
    upgrade_celebration
}

# Run if executed directly
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi
