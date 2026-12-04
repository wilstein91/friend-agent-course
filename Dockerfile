# 에이전트 서비스 실행 환경
# 1) 시작 이미지와 Python 버전을 고정한다.
FROM python:3.13-slim-bookworm

# 2) 운영체제 프로그램 설치: 사진 글자 읽기에 쓰는 tesseract 와 한국어 데이터.
#    설치가 끝나면 내려받은 패키지 목록 캐시를 지워 이미지를 줄인다.
RUN apt-get update \
    && apt-get install -y --no-install-recommends tesseract-ocr tesseract-ocr-kor \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# 3) 라이브러리 설치. requirements.txt 만 먼저 복사해서, 코드만 바뀐 빌드에서는 이 단계를 캐시로 건너뛴다.
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# 4) 코드 복사. 넣지 않을 파일(.env 포함)은 .dockerignore 에 적는다.
COPY . .

# 5) 관리자(root)가 아닌 사용자로 실행한다.
RUN useradd --create-home appuser
USER appuser

# 6) Cloud Run이 알려 주는 PORT 환경변수의 포트로 실행한다(없으면 8080).
#    exec 를 붙여 uvicorn 이 컨테이너의 첫 프로세스가 되어 Ctrl+C·종료 신호를 직접 받게 한다.
CMD ["sh", "-c", "exec uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-8080}"]
