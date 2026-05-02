#!/bin/bash

ROLE="$1"
PROBLEMS=()

print_ok() {
  echo "[정상] $1"
}

print_warn() {
  echo "[경고] $1"
  PROBLEMS+=("$2")
}

echo "================================"
echo "서버 헬스체크 시작"
echo "역할: ${ROLE}"
echo "호스트명: $(hostname)"
echo "================================"

# 1. CPU
CPU_IDLE=$(top -bn1 | awk '/Cpu/ {print $8}')
CPU_USAGE=$(awk "BEGIN {print 100 - $CPU_IDLE}")

echo
echo "1. CPU 사용률: ${CPU_USAGE}%"
if awk "BEGIN {exit !($CPU_USAGE > 50)}"; then
  print_warn "CPU 사용률이 높습니다." 1
else
  print_ok "CPU 사용률 정상"
fi

# 2. Memory
MEM_USAGE=$(free | awk '/Mem:/ {printf "%.0f", $3/$2 * 100}')

echo
echo "2. 메모리 사용률: ${MEM_USAGE}%"
if [ "$MEM_USAGE" -gt 80 ]; then
  print_warn "메모리 사용률이 높습니다." 2
else
  print_ok "메모리 사용률 정상"
fi

# 3. Disk
DISK_USAGE=$(df / | awk 'NR==2 {gsub("%","",$5); print $5}')

echo
echo "3. 루트 디스크 사용률: ${DISK_USAGE}%"
if [ "$DISK_USAGE" -gt 80 ]; then
  print_warn "디스크 사용률이 높습니다." 3
else
  print_ok "디스크 사용률 정상"
fi

# 4. Network
echo
echo "4. 네트워크 상태"
if ip route | grep -q default; then
  print_ok "기본 게이트웨이 확인"
else
  print_warn "기본 게이트웨이가 없습니다." 4
fi

# 5. SELinux
echo
echo "5. SELinux 상태: $(getenforce 2>/dev/null || echo unknown)"

# 6. firewalld
echo
echo "6. firewalld 상태"
if systemctl is-active --quiet firewalld; then
  print_ok "firewalld 실행 중"
else
  print_warn "firewalld가 실행 중이 아닙니다." 6
fi

# 역할별 점검
echo
echo "역할별 서비스 점검"

case "$ROLE" in
  web)
    echo "7. 웹 서비스 상태"
    if systemctl is-active --quiet nginx || systemctl is-active --quiet httpd; then
      print_ok "웹 서비스 실행 중"
    else
      print_warn "nginx/httpd 서비스가 실행 중이 아닙니다." 7
    fi

    echo "8. 80 포트 상태"
    if ss -lnt | grep -q ':80 '; then
      print_ok "80 포트 LISTEN 중"
    else
      print_warn "80 포트가 열려 있지 않습니다." 8
    fi
    ;;

  was)
    echo "7. FastAPI/Uvicorn 프로세스 상태"
    if pgrep -f "uvicorn" >/dev/null; then
      print_ok "uvicorn 프로세스 실행 중"
    else
      print_warn "uvicorn 프로세스가 없습니다." 7
    fi

    echo "8. 8000 포트 상태"
    if ss -lnt | grep -q ':8000 '; then
      print_ok "8000 포트 LISTEN 중"
    else
      print_warn "8000 포트가 열려 있지 않습니다." 8
    fi
    ;;

  db)
    echo "7. DB 서비스 상태"
    if systemctl is-active --quiet mariadb; then
      print_ok "MariaDB 실행 중"
    else
      print_warn "MariaDB가 실행 중이 아닙니다." 7
    fi

    echo "8. 3306 포트 상태"
    if ss -lnt | grep -q ':3306 '; then
      print_ok "3306 포트 LISTEN 중"
    else
      print_warn "3306 포트가 열려 있지 않습니다." 8
    fi
    ;;

  *)
    print_warn "알 수 없는 서버 역할입니다: $ROLE" 99
    ;;
esac

echo
echo "================================"
echo "점검 결과 요약"
echo "================================"

if [ "${#PROBLEMS[@]}" -eq 0 ]; then
  echo "전체 점검 정상"
  exit 0
else
  echo "문제 항목 번호: ${PROBLEMS[*]}"
  echo
  exit 1
fi

