#!/bin/bash
#===============================================================================
#
#    _   _ _____ ____  _   _ _        _
#   | \ | | ____| __ )| | | | |      / \
#   |  \| |  _| |  _ \| | | | |     / _ \
#   | |\  | |___| |_) | |_| | |___ / ___ \
#   |_| \_|_____|____/ \___/|_____/_/   \_\
#
#   NEBULA SQL SERVER CLI
#   UNLIMITED EDITION - COMMAND CENTER
#
#===============================================================================

set -e

# ===== NEBULA COLOR PALETTE =====
CYAN='\033[38;2;0;229;255m'
PURPLE='\033[38;2;168;85;247m'
PINK='\033[38;2;255;20;147m'
BOLD='\033[1m'
DIM='\033[2m'
NC='\033[0m'

GRAD1='\033[38;2;0;229;255m'
GRAD2='\033[38;2;84;157;251m'
GRAD3='\033[38;2;168;85;247m'
GRAD4='\033[38;2;211;52;197m'
GRAD5='\033[38;2;255;20;147m'

# ===== CONFIGURATION =====
CRED_FILE="/var/nebula/.nebula-credentials"
if [ -f "$CRED_FILE" ]; then
    source "$CRED_FILE"
fi

CONTAINER_NAME="${NEBULA_CONTAINER:-nebula-sql}"
SA_PASSWORD="${NEBULA_SA_PASSWORD:-}"
SQL_PORT="${NEBULA_PORT:-1433}"

# ===== MINI BANNER =====
print_mini_banner() {
    echo ""
    echo -e "${GRAD1}  ╔═${GRAD2}══${GRAD3}══${GRAD4}══${GRAD5}═╗${NC}"
    echo -e "${GRAD1}  ║${NC} ${BOLD}NEBULA${NC} ${GRAD5}║${NC}"
    echo -e "${GRAD1}  ╚═${GRAD2}══${GRAD3}══${GRAD4}══${GRAD5}═╝${NC}"
    echo ""
}

# ===== FULL BANNER =====
print_banner() {
    echo ""
    echo -e "${GRAD1}    ███╗   ██╗${GRAD2}███████╗${GRAD3}██████╗ ${GRAD4}██╗   ██╗${GRAD5}██╗      █████╗ ${NC}"
    echo -e "${GRAD1}    ████╗  ██║${GRAD2}██╔════╝${GRAD3}██╔══██╗${GRAD4}██║   ██║${GRAD5}██║     ██╔══██╗${NC}"
    echo -e "${GRAD1}    ██╔██╗ ██║${GRAD2}█████╗  ${GRAD3}██████╔╝${GRAD4}██║   ██║${GRAD5}██║     ███████║${NC}"
    echo -e "${GRAD1}    ██║╚██╗██║${GRAD2}██╔══╝  ${GRAD3}██╔══██╗${GRAD4}██║   ██║${GRAD5}██║     ██╔══██║${NC}"
    echo -e "${GRAD1}    ██║ ╚████║${GRAD2}███████╗${GRAD3}██████╔╝${GRAD4}╚██████╔╝${GRAD5}███████╗██║  ██║${NC}"
    echo -e "${GRAD1}    ╚═╝  ╚═══╝${GRAD2}╚══════╝${GRAD3}╚═════╝ ${GRAD4} ╚═════╝ ${GRAD5}╚══════╝╚═╝  ╚═╝${NC}"
    echo ""
    echo -e "${PURPLE}                 ═══ ${NC}${BOLD}SQL SERVER CLI${NC}${PURPLE} ═══${NC}"
    echo -e "${DIM}                  Unlimited Edition${NC}"
    echo ""
}

# ===== HELPER FUNCTIONS =====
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

check_container() {
    if ! docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
        nebula_error "Container ${CONTAINER_NAME} is not running!"
        echo ""
        exit 1
    fi
}

# ===== STATUS COMMAND =====
cmd_status() {
    print_mini_banner
    echo -e "  ${PURPLE}╭─${NC} ${BOLD}${CYAN}NEBULA STATUS${NC}"
    echo -e "  ${PURPLE}│${NC}"

    # Container status
    if docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
        local status=$(docker inspect --format='{{.State.Status}}' "$CONTAINER_NAME")
        local uptime=$(docker inspect --format='{{.State.StartedAt}}' "$CONTAINER_NAME")
        local image=$(docker inspect --format='{{.Config.Image}}' "$CONTAINER_NAME")

        echo -e "  ${PURPLE}│${NC}  ${CYAN}Container:${NC}  ${BOLD}${CONTAINER_NAME}${NC}"
        echo -e "  ${PURPLE}│${NC}  ${CYAN}Status:${NC}     ${CYAN}●${NC} ${status^^}"
        echo -e "  ${PURPLE}│${NC}  ${CYAN}Image:${NC}      ${image}"
        echo -e "  ${PURPLE}│${NC}  ${CYAN}Started:${NC}    ${uptime}"
        echo -e "  ${PURPLE}│${NC}  ${CYAN}Port:${NC}       ${SQL_PORT}"
        echo -e "  ${PURPLE}│${NC}"

        # SQL Server version
        if [ -n "$SA_PASSWORD" ]; then
            local version=$(docker exec "$CONTAINER_NAME" /opt/mssql-tools*/bin/sqlcmd \
                -S localhost -U sa -P "$SA_PASSWORD" \
                -Q "SET NOCOUNT ON; SELECT SERVERPROPERTY('ProductVersion')" -h -1 2>/dev/null | head -1 | tr -d ' ')

            local edition=$(docker exec "$CONTAINER_NAME" /opt/mssql-tools*/bin/sqlcmd \
                -S localhost -U sa -P "$SA_PASSWORD" \
                -Q "SET NOCOUNT ON; SELECT SERVERPROPERTY('Edition')" -h -1 2>/dev/null | head -1)

            echo -e "  ${PURPLE}│${NC}  ${GRAD3}SQL Server Info:${NC}"
            echo -e "  ${PURPLE}│${NC}  ${CYAN}Version:${NC}    ${version}"
            echo -e "  ${PURPLE}│${NC}  ${CYAN}Edition:${NC}    ${edition}"
        fi
    else
        echo -e "  ${PURPLE}│${NC}  ${PINK}●${NC} Container not running"
    fi

    echo -e "  ${PURPLE}│${NC}"
    echo -e "  ${PURPLE}╰─${NC} ${DIM}$(date)${NC}"
    echo ""
}

# ===== CONNECT COMMAND =====
cmd_connect() {
    print_mini_banner
    check_container

    if [ -z "$SA_PASSWORD" ]; then
        nebula_error "SA password not found in credentials file"
        exit 1
    fi

    nebula_info "Connecting to Nebula SQL Server..."
    echo ""

    docker exec -it "$CONTAINER_NAME" /opt/mssql-tools*/bin/sqlcmd \
        -S localhost -U sa -P "$SA_PASSWORD" \
        -Q "SET NOCOUNT ON; SELECT 'Connected to ' + @@SERVERNAME + ' - ' + @@VERSION" 2>/dev/null

    echo ""
    nebula_info "Starting interactive SQL session..."
    echo -e "  ${DIM}Type 'GO' to execute queries, 'EXIT' to quit${NC}"
    echo ""

    docker exec -it "$CONTAINER_NAME" /opt/mssql-tools*/bin/sqlcmd \
        -S localhost -U sa -P "$SA_PASSWORD"
}

# ===== QUERY COMMAND =====
cmd_query() {
    local query="$1"

    if [ -z "$query" ]; then
        nebula_error "Usage: nebula-cli.sh query \"SELECT * FROM table\""
        exit 1
    fi

    check_container

    docker exec "$CONTAINER_NAME" /opt/mssql-tools*/bin/sqlcmd \
        -S localhost -U sa -P "$SA_PASSWORD" \
        -Q "$query"
}

# ===== DATABASES COMMAND =====
cmd_databases() {
    print_mini_banner
    check_container

    echo -e "  ${PURPLE}╭─${NC} ${BOLD}${CYAN}DATABASES${NC}"
    echo -e "  ${PURPLE}│${NC}"

    docker exec "$CONTAINER_NAME" /opt/mssql-tools*/bin/sqlcmd \
        -S localhost -U sa -P "$SA_PASSWORD" \
        -Q "SET NOCOUNT ON; SELECT name, state_desc, recovery_model_desc FROM sys.databases ORDER BY name" \
        2>/dev/null | while read line; do
            echo -e "  ${PURPLE}│${NC}  ${line}"
        done

    echo -e "  ${PURPLE}│${NC}"
    echo -e "  ${PURPLE}╰─${NC}"
    echo ""
}

# ===== BACKUP COMMAND =====
cmd_backup() {
    local db_name="${1:-all}"

    print_mini_banner
    check_container

    echo -e "  ${PURPLE}╭─${NC} ${BOLD}${CYAN}BACKUP${NC}"
    echo -e "  ${PURPLE}│${NC}"

    local backup_dir="/var/opt/mssql/backup"
    local timestamp=$(date +%Y%m%d_%H%M%S)

    if [ "$db_name" == "all" ]; then
        # Backup all user databases
        local databases=$(docker exec "$CONTAINER_NAME" /opt/mssql-tools*/bin/sqlcmd \
            -S localhost -U sa -P "$SA_PASSWORD" \
            -Q "SET NOCOUNT ON; SELECT name FROM sys.databases WHERE name NOT IN ('master','tempdb','model','msdb')" \
            -h -1 2>/dev/null | tr -d ' ' | grep -v '^$')

        while IFS= read -r db; do
            if [ -n "$db" ]; then
                echo -e "  ${PURPLE}│${NC}  ${CYAN}→${NC} Backing up: ${BOLD}${db}${NC}"
                docker exec "$CONTAINER_NAME" /opt/mssql-tools*/bin/sqlcmd \
                    -S localhost -U sa -P "$SA_PASSWORD" \
                    -Q "BACKUP DATABASE [${db}] TO DISK = N'${backup_dir}/${db}_${timestamp}.bak' WITH FORMAT, COMPRESSION" \
                    &>/dev/null
                echo -e "  ${PURPLE}│${NC}    ${CYAN}✓${NC} ${db}_${timestamp}.bak"
            fi
        done <<< "$databases"
    else
        echo -e "  ${PURPLE}│${NC}  ${CYAN}→${NC} Backing up: ${BOLD}${db_name}${NC}"
        docker exec "$CONTAINER_NAME" /opt/mssql-tools*/bin/sqlcmd \
            -S localhost -U sa -P "$SA_PASSWORD" \
            -Q "BACKUP DATABASE [${db_name}] TO DISK = N'${backup_dir}/${db_name}_${timestamp}.bak' WITH FORMAT, COMPRESSION"
        echo -e "  ${PURPLE}│${NC}    ${CYAN}✓${NC} ${db_name}_${timestamp}.bak"
    fi

    echo -e "  ${PURPLE}│${NC}"
    echo -e "  ${PURPLE}╰─${NC} ${CYAN}Backup complete${NC}"
    echo ""
}

# ===== RESTORE COMMAND =====
cmd_restore() {
    local backup_file="$1"
    local db_name="$2"

    if [ -z "$backup_file" ] || [ -z "$db_name" ]; then
        nebula_error "Usage: nebula-cli.sh restore <backup_file.bak> <database_name>"
        exit 1
    fi

    print_mini_banner
    check_container

    echo -e "  ${PURPLE}╭─${NC} ${BOLD}${CYAN}RESTORE${NC}"
    echo -e "  ${PURPLE}│${NC}"
    echo -e "  ${PURPLE}│${NC}  ${CYAN}File:${NC}     ${backup_file}"
    echo -e "  ${PURPLE}│${NC}  ${CYAN}Database:${NC} ${db_name}"
    echo -e "  ${PURPLE}│${NC}"

    docker exec "$CONTAINER_NAME" /opt/mssql-tools*/bin/sqlcmd \
        -S localhost -U sa -P "$SA_PASSWORD" \
        -Q "RESTORE DATABASE [${db_name}] FROM DISK = N'/var/opt/mssql/backup/${backup_file}' WITH REPLACE"

    echo -e "  ${PURPLE}│${NC}"
    echo -e "  ${PURPLE}╰─${NC} ${CYAN}Restore complete${NC}"
    echo ""
}

# ===== LOGS COMMAND =====
cmd_logs() {
    local lines="${1:-50}"

    print_mini_banner
    check_container

    echo -e "  ${PURPLE}╭─${NC} ${BOLD}${CYAN}LOGS${NC} ${DIM}(last ${lines} lines)${NC}"
    echo -e "  ${PURPLE}│${NC}"

    docker logs --tail "$lines" "$CONTAINER_NAME" 2>&1 | while read line; do
        echo -e "  ${PURPLE}│${NC}  ${DIM}${line}${NC}"
    done

    echo -e "  ${PURPLE}│${NC}"
    echo -e "  ${PURPLE}╰─${NC}"
    echo ""
}

# ===== START COMMAND =====
cmd_start() {
    print_mini_banner

    if docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
        nebula_warn "Container is already running"
    else
        nebula_info "Starting Nebula SQL Server..."
        docker start "$CONTAINER_NAME"
        nebula_success "Container started"
    fi
    echo ""
}

# ===== STOP COMMAND =====
cmd_stop() {
    print_mini_banner

    if docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
        nebula_info "Stopping Nebula SQL Server..."
        docker stop "$CONTAINER_NAME"
        nebula_success "Container stopped"
    else
        nebula_warn "Container is not running"
    fi
    echo ""
}

# ===== RESTART COMMAND =====
cmd_restart() {
    print_mini_banner
    nebula_info "Restarting Nebula SQL Server..."
    docker restart "$CONTAINER_NAME"
    nebula_success "Container restarted"
    echo ""
}

# ===== SHELL COMMAND =====
cmd_shell() {
    check_container
    nebula_info "Opening shell in container..."
    echo ""
    docker exec -it "$CONTAINER_NAME" /bin/bash
}

# ===== STATS COMMAND =====
cmd_stats() {
    print_mini_banner
    check_container

    echo -e "  ${PURPLE}╭─${NC} ${BOLD}${CYAN}RESOURCE USAGE${NC}"
    echo -e "  ${PURPLE}│${NC}"

    docker stats "$CONTAINER_NAME" --no-stream --format \
        "  ${PURPLE}│${NC}  ${CYAN}CPU:${NC}     {{.CPUPerc}}\n  ${PURPLE}│${NC}  ${CYAN}Memory:${NC}  {{.MemUsage}}\n  ${PURPLE}│${NC}  ${CYAN}Net I/O:${NC} {{.NetIO}}\n  ${PURPLE}│${NC}  ${CYAN}Disk:${NC}    {{.BlockIO}}"

    echo -e "  ${PURPLE}│${NC}"
    echo -e "  ${PURPLE}╰─${NC}"
    echo ""
}

# ===== CONNECTIONS COMMAND =====
cmd_connections() {
    print_mini_banner
    check_container

    echo -e "  ${PURPLE}╭─${NC} ${BOLD}${CYAN}ACTIVE CONNECTIONS${NC}"
    echo -e "  ${PURPLE}│${NC}"

    docker exec "$CONTAINER_NAME" /opt/mssql-tools*/bin/sqlcmd \
        -S localhost -U sa -P "$SA_PASSWORD" \
        -Q "SET NOCOUNT ON; SELECT session_id, login_name, host_name, program_name, status FROM sys.dm_exec_sessions WHERE is_user_process = 1" \
        2>/dev/null | while read line; do
            echo -e "  ${PURPLE}│${NC}  ${line}"
        done

    echo -e "  ${PURPLE}│${NC}"
    echo -e "  ${PURPLE}╰─${NC}"
    echo ""
}

# ===== CREATE DATABASE COMMAND =====
cmd_create() {
    local db_name="$1"

    if [ -z "$db_name" ]; then
        nebula_error "Usage: nebula-cli.sh create <database_name>"
        exit 1
    fi

    print_mini_banner
    check_container

    echo -e "  ${PURPLE}╭─${NC} ${BOLD}${CYAN}CREATE DATABASE${NC}"
    echo -e "  ${PURPLE}│${NC}"
    echo -e "  ${PURPLE}│${NC}  Creating: ${BOLD}${db_name}${NC}"

    docker exec "$CONTAINER_NAME" /opt/mssql-tools*/bin/sqlcmd \
        -S localhost -U sa -P "$SA_PASSWORD" \
        -Q "CREATE DATABASE [${db_name}]"

    echo -e "  ${PURPLE}│${NC}  ${CYAN}✓${NC} Database created successfully"
    echo -e "  ${PURPLE}│${NC}"
    echo -e "  ${PURPLE}╰─${NC}"
    echo ""
}

# ===== DROP DATABASE COMMAND =====
cmd_drop() {
    local db_name="$1"

    if [ -z "$db_name" ]; then
        nebula_error "Usage: nebula-cli.sh drop <database_name>"
        exit 1
    fi

    print_mini_banner

    echo -e "  ${PINK}⚠${NC}  ${BOLD}WARNING:${NC} This will permanently delete database '${db_name}'!"
    read -p "  Are you sure? (type 'yes' to confirm): " confirm

    if [ "$confirm" != "yes" ]; then
        nebula_info "Operation cancelled"
        exit 0
    fi

    check_container

    echo -e "  ${PURPLE}╭─${NC} ${BOLD}${PINK}DROP DATABASE${NC}"
    echo -e "  ${PURPLE}│${NC}"
    echo -e "  ${PURPLE}│${NC}  Dropping: ${BOLD}${db_name}${NC}"

    docker exec "$CONTAINER_NAME" /opt/mssql-tools*/bin/sqlcmd \
        -S localhost -U sa -P "$SA_PASSWORD" \
        -Q "DROP DATABASE [${db_name}]"

    echo -e "  ${PURPLE}│${NC}  ${CYAN}✓${NC} Database dropped"
    echo -e "  ${PURPLE}│${NC}"
    echo -e "  ${PURPLE}╰─${NC}"
    echo ""
}

# ===== HELP COMMAND =====
cmd_help() {
    print_banner

    echo -e "  ${PURPLE}╔═══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "  ${PURPLE}║${NC}                      ${BOLD}AVAILABLE COMMANDS${NC}                       ${PURPLE}║${NC}"
    echo -e "  ${PURPLE}╠═══════════════════════════════════════════════════════════════╣${NC}"
    echo -e "  ${PURPLE}║${NC}                                                               ${PURPLE}║${NC}"
    echo -e "  ${PURPLE}║${NC}  ${CYAN}${BOLD}Server Management:${NC}                                         ${PURPLE}║${NC}"
    echo -e "  ${PURPLE}║${NC}    ${GRAD3}status${NC}          Show server status and info               ${PURPLE}║${NC}"
    echo -e "  ${PURPLE}║${NC}    ${GRAD3}start${NC}           Start the SQL Server container            ${PURPLE}║${NC}"
    echo -e "  ${PURPLE}║${NC}    ${GRAD3}stop${NC}            Stop the SQL Server container             ${PURPLE}║${NC}"
    echo -e "  ${PURPLE}║${NC}    ${GRAD3}restart${NC}         Restart the container                     ${PURPLE}║${NC}"
    echo -e "  ${PURPLE}║${NC}    ${GRAD3}logs [n]${NC}        Show last n log lines (default: 50)       ${PURPLE}║${NC}"
    echo -e "  ${PURPLE}║${NC}    ${GRAD3}stats${NC}           Show resource usage statistics            ${PURPLE}║${NC}"
    echo -e "  ${PURPLE}║${NC}    ${GRAD3}shell${NC}           Open bash shell in container              ${PURPLE}║${NC}"
    echo -e "  ${PURPLE}║${NC}                                                               ${PURPLE}║${NC}"
    echo -e "  ${PURPLE}║${NC}  ${CYAN}${BOLD}Database Operations:${NC}                                       ${PURPLE}║${NC}"
    echo -e "  ${PURPLE}║${NC}    ${GRAD3}connect${NC}         Open interactive SQL session              ${PURPLE}║${NC}"
    echo -e "  ${PURPLE}║${NC}    ${GRAD3}query \"SQL\"${NC}     Execute a SQL query                       ${PURPLE}║${NC}"
    echo -e "  ${PURPLE}║${NC}    ${GRAD3}databases${NC}       List all databases                        ${PURPLE}║${NC}"
    echo -e "  ${PURPLE}║${NC}    ${GRAD3}connections${NC}     Show active connections                   ${PURPLE}║${NC}"
    echo -e "  ${PURPLE}║${NC}    ${GRAD3}create <name>${NC}   Create a new database                     ${PURPLE}║${NC}"
    echo -e "  ${PURPLE}║${NC}    ${GRAD3}drop <name>${NC}     Drop a database (with confirmation)       ${PURPLE}║${NC}"
    echo -e "  ${PURPLE}║${NC}                                                               ${PURPLE}║${NC}"
    echo -e "  ${PURPLE}║${NC}  ${CYAN}${BOLD}Backup & Restore:${NC}                                          ${PURPLE}║${NC}"
    echo -e "  ${PURPLE}║${NC}    ${GRAD3}backup [db]${NC}     Backup database (or all if not specified) ${PURPLE}║${NC}"
    echo -e "  ${PURPLE}║${NC}    ${GRAD3}restore <f> <d>${NC} Restore backup file to database           ${PURPLE}║${NC}"
    echo -e "  ${PURPLE}║${NC}                                                               ${PURPLE}║${NC}"
    echo -e "  ${PURPLE}║${NC}  ${CYAN}${BOLD}Help:${NC}                                                      ${PURPLE}║${NC}"
    echo -e "  ${PURPLE}║${NC}    ${GRAD3}help${NC}            Show this help message                    ${PURPLE}║${NC}"
    echo -e "  ${PURPLE}║${NC}    ${GRAD3}version${NC}         Show version information                  ${PURPLE}║${NC}"
    echo -e "  ${PURPLE}║${NC}                                                               ${PURPLE}║${NC}"
    echo -e "  ${PURPLE}╚═══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "  ${DIM}Examples:${NC}"
    echo -e "    ${CYAN}\$${NC} ./nebula-cli.sh status"
    echo -e "    ${CYAN}\$${NC} ./nebula-cli.sh connect"
    echo -e "    ${CYAN}\$${NC} ./nebula-cli.sh query \"SELECT @@VERSION\""
    echo -e "    ${CYAN}\$${NC} ./nebula-cli.sh backup mydb"
    echo ""
}

# ===== VERSION COMMAND =====
cmd_version() {
    print_mini_banner
    echo -e "  ${CYAN}Nebula SQL Server CLI${NC}"
    echo -e "  ${DIM}Version: UNLIMITED${NC}"
    echo -e "  ${DIM}Edition: Beyond God-Tier${NC}"
    echo ""
}

# ===== MAIN =====
main() {
    local command="${1:-help}"
    shift 2>/dev/null || true

    case "$command" in
        status)      cmd_status ;;
        start)       cmd_start ;;
        stop)        cmd_stop ;;
        restart)     cmd_restart ;;
        connect)     cmd_connect ;;
        query)       cmd_query "$@" ;;
        databases|dbs) cmd_databases ;;
        backup)      cmd_backup "$@" ;;
        restore)     cmd_restore "$@" ;;
        logs)        cmd_logs "$@" ;;
        shell|bash)  cmd_shell ;;
        stats)       cmd_stats ;;
        connections) cmd_connections ;;
        create)      cmd_create "$@" ;;
        drop)        cmd_drop "$@" ;;
        help|--help|-h) cmd_help ;;
        version|--version|-v) cmd_version ;;
        *)
            nebula_error "Unknown command: $command"
            echo -e "  Run ${CYAN}./nebula-cli.sh help${NC} for usage"
            exit 1
            ;;
    esac
}

main "$@"
