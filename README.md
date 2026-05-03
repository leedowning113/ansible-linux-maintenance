# Ansible 기반 3-Tier Linux 서버 점검 자동화

실제 서비스가 동작하는 Web/WAS/DB 3-tier Rocky Linux 서버 환경을 구성하고, Ansible을 활용해 서버 운영 점검을 자동화한 프로젝트입니다.

## 구성 환경

| 역할 | 호스트 | IP | 주요 서비스 |
|---|---|---|---|
| Control | ansible | 192.168.45.174 | Ansible 관리 노드 |
| Web | web01 | 192.168.45.200 | Nginx/httpd, React |
| WAS | was01 | 192.168.45.201 | FastAPI, Uvicorn |
| DB | db01 | 192.168.45.202 | MariaDB |

## 주요 기능

- `svc_ansible` 자동화 계정 생성 및 sudo 권한 설정
- Rocky Linux 패키지 업데이트 및 재부팅 필요 여부 확인
- 점검 스크립트 배포 및 원격 실행
- CPU, Memory, Disk, Network, SELinux, firewalld 상태 점검
- 서버 역할별 서비스 및 포트 상태 점검
- CPU 과부하 상황에서 문제 항목 탐지 확인

## 디렉터리 구조

```text
.
├── ansible.cfg
├── inventories
│   └── dev.ini
├── playbooks
│   ├── bootstrap.yml
│   ├── deploy-check.yml
│   └── update-packages.yml
└── roles
    ├── bootstrap
    │   ├── defaults
    │   │   └── main.yml
    │   └── tasks
    │       └── main.yml
    ├── health_check
    │   ├── files
    │   │   └── health-check.sh
    │   └── tasks
    │       └── main.yml
    └── package_update
        └── tasks
            └── main.yml
```

## 실행 순서

```bash
# 1. 초기 연결 확인
ansible linux_servers -m ping

# 2. 자동화 계정 생성
ansible-playbook playbooks/bootstrap.yml

# 3. 패키지 업데이트
ansible-playbook playbooks/update-packages.yml

# 4. 점검 스크립트 배포 및 실행
ansible-playbook playbooks/deploy-check.yml
```

## Health Check 항목

공통 점검:

- CPU 사용률
- 메모리 사용률
- 디스크 사용률
- 네트워크 기본 게이트웨이
- SELinux 상태
- firewalld 상태

역할별 점검:

- Web: 웹 서비스 상태, 80 포트
- WAS: Uvicorn/FastAPI 상태, 8000 포트
- DB: MariaDB 상태, 3306 포트

## 개선 예정

- 점검 결과 파일 저장 및 이력 관리
- SMTP 메일 서버 연동을 통한 이메일 알림 자동화
- 점검 결과 대시보드 연동
- 서버 로그 수집 및 장애 분석 체계 구축
