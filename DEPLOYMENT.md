# Docker 서버 자동 배포

Git 저장소 루트는 `homepick`입니다. GitHub Actions 파일은 이 폴더의
`.github/workflows/deploy.yml`에 있어야 합니다. 작업영역 바깥쪽의
`.gtihub/workflows/deploy.yml`은 오타가 있고 저장소 밖이므로 실행되지 않습니다.

## 서버 준비 (최초 1회)

Ubuntu 등 **Linux amd64 (x86_64)** 서버에 Docker, Bash, gzip, flock을 설치합니다.
SSH 계정은 sudo 없이 Docker를 실행할 수 있어야 합니다.
GitHub 실행기가 서버 SSH 포트에 접속할 수 있도록 방화벽을 설정합니다.
서비스 포트(기본 8080)는 사용할 프록시 또는 클라이언트에 개방합니다.
ARM/Graviton 서버에는 현재 빌드 플랫폼을 그대로 사용할 수 없습니다.

SSH 계정으로 서버에서 다음 파일을 만듭니다.

```bash
mkdir -p ~/homepick
chmod 700 ~/homepick
touch ~/homepick/.env
chmod 600 ~/homepick/.env
nano ~/homepick/.env
```

`.env` 내용 (따옴표 없이 실제 값 입력):

```dotenv
DB_HOST=your-database-host
DB_PORT=4000
DB_DATABASE=homepick
DB_USERNAME=your-database-user
DB_PASSWORD=your-database-password
```

MySQL 기본 포트는 3306, TiDB Cloud는 일반적으로 4000입니다.
DB는 컨테이너에서 접근 가능해야 하며 현재 JDBC 설정은 SSL을 사용합니다.
DB 비밀번호는 서버에만 보관하며 Git에 커밋하지 않습니다.

## GitHub 설정

저장소 Settings → Secrets and variables → Actions에 등록합니다.

| 종류 | 이름 | 값 |
| --- | --- | --- |
| Secret | SSH_HOST | 서버 IP 또는 호스트명 |
| Secret | SSH_USER | SSH 사용자명 (예: ubuntu) |
| Secret | SSH_PRIVATE_KEY | 서버 접속용 개인키 전체 내용 |
| Secret | SSH_KNOWN_HOSTS | 신뢰할 수 있는 경로로 지문을 확인한 서버 known_hosts 항목 |
| Variable | SSH_PORT | 선택, 기본 22 |
| Variable | APP_PORT | 선택, 기본 8080 |

`SSH_KNOWN_HOSTS`는 `ssh-keyscan -p 22 서버주소`로 수집할 수 있지만,
서버 콘솔 등으로 호스트키 지문을 확인한 후 등록합니다.
22가 아닌 포트에서는 `[호스트]:포트` 형식의 known_hosts 항목을 사용합니다.

## 실행 방식

- main PR에서는 Docker 이미지 빌드를 검증합니다.
- main push 또는 main의 수동 실행에서는 이미지를 빌드하고 SSH로 전송합니다.
- 서버의 기존 `homepick` 컨테이너를 중지하고 새 컨테이너로 교체합니다.
- `/login` HTTP 확인이 성공하면 배포 완료이며, 실패하면 이전 컨테이너를 복구합니다.
- 교체 중 짧은 서비스 중단이 있습니다. `/login` 확인은 DB 기능 전체를 검증하지 않습니다.
- 이미지 레지스트리는 사용하지 않으며 서버의 이전 이미지는 자동 삭제하지 않습니다.
- `bootJar`만 실행하므로 자동 테스트는 실행하지 않습니다.

두 Spring Boot 진입점 중 현재 프로젝트 group과 일치하는
`com.onrender.homepick.HomepickApplication`을 실행 대상으로 지정했습니다.
Gradle wrapper JAR도 반드시 함께 커밋해야 합니다 (`.gitignore` 예외 추가됨).

로컬 빌드 및 실행은 저장소 루트에서 진행합니다.

```bash
docker build -f src/Dockerfile -t homepick:local .
docker run --rm --env-file /path/to/homepick.env -p 8080:8080 homepick:local
```
