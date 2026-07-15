#!/bin/bash

# 1. 실행 중인 프로세스 종료 (안전한 예외 처리)
# pgrep으로 프로세스 ID가 있을 때만 pkill을 수행하여 에러 코드 반환을 방지합니다.
PID=$(pgrep -f todoApp-0.0.1-SNAPSHOT.jar)
if [ -n "$PID" ]; then
    echo "Stopping running application (PID: $PID)..."
    kill -15 "$PID"
    sleep 5
    # 여전히 꺼지지 않았다면 강제 종료
    kill -9 "$PID" 2>/dev/null || true
else
    echo "No application running."
fi

# 2. 새 JAR 파일 실행 (젠킨스 SSH 세션 분리 설정 반영)
# 'nohup' 실행 시 입력(</dev/null)을 완전히 차단하여 젠킨스가 세션을 즉시 닫고 성공으로 인식하게 만듭니다.
echo "Starting new application..."
nohup /usr/bin/java -jar /home/ec2-user/todoApp-0.0.1-SNAPSHOT.jar > /home/ec2-user/app.log 2>&1 < /dev/null &

# 3. 프로세스가 백그라운드에서 정상적으로 시작되었는지 잠시 대기 후 확인
sleep 3
if pgrep -f todoApp-0.0.1-SNAPSHOT.jar > /dev/null; then
    echo "Application deployment completed successfully."
    exit 0
else
    echo "Application failed to start. Please check /home/ec2-user/app.log"
    exit 1
fi