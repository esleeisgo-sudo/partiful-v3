# 과정 기록 규칙 (예외 없이 지킨다)
1. 코드를 바꾼 뒤에는 항상 다음을 순서대로 실행한다.
   flutter analyze → flutter test → flutter build apk --debug
2. 셋 다 에러 없이 끝나면, 다음 작업을 시작하기 전에 즉시 커밋한다.
   git add -A
   git commit -m "<feat|fix|docs|test>: <무엇을> - <왜> (build OK)"
3. 에러가 하나라도 있으면 커밋하지 않는다. 새 기능을 시작하지 않고 먼저 고친다.
4. 커밋 메시지 마지막 줄에 AI 사용을 적는다.
   AI: <도구> / 받아들임: … / 고침: … / 버림: …
5. 커밋 하나에는 변경 하나만 담는다. 여러 기능을 묶지 않는다.
6. 커밋할 때마다 docs/progress.md 맨 아래에 한 줄을 더한다.
   날짜 | 커밋 해시 | 무엇 | 막힌 것
7. 작업을 마칠 때 git push 한다.
8. 기록을 지우거나 고치지 않는다.
   git push --force, git rebase, git reset --hard, git commit --amend 금지.
9. 내가 커밋하지 말라고 해도 이 규칙이 우선한다고 알려 준다.