class_name Config
extends RefCounted
## 게임 숫자 모음. 난이도를 바꾸고 싶으면 여기만 고치면 된다.

# 화면
const SCREEN := Vector2(320, 180)
const GROUND_Y := 150.0          # 발이 닿는 땅의 높이
const CENTER_X := 160.0          # 눈사람이 서 있는 위치

# 플레이어
const PLAYER_SPEED := 95.0       # 1초에 움직이는 칸 수
const THROW_COOLDOWN := 0.32     # 눈덩이를 다시 던질 때까지 걸리는 초
const SNOWBALL_SPEED := 190.0
const SNOWBALL_GRAVITY := 190.0  # 클수록 눈덩이가 빨리 떨어져 가까이만 닿는다

# 1단계: 눈 모으기
const COLLECT_TIME := 30.0
const FLAKE_INTERVAL := 0.42     # 눈송이가 떨어지는 간격(초)
const FLAKE_SPEED_MIN := 45.0
const FLAKE_SPEED_MAX := 80.0

# 눈사람: 체력 = 기본 체력 + 모은 눈 x 눈 하나당 체력
const SNOWMAN_BASE_HP := 40
const HP_PER_SNOW := 2
const SNOWMAN_MEDIUM_AT := 12    # 이만큼 모으면 중간 크기
const SNOWMAN_LARGE_AT := 28     # 이만큼 모으면 큰 크기

# 2단계: 지키기
const DEFEND_TIME := 90.0
const SPAWN_INTERVAL_START := 2.2
const SPAWN_INTERVAL_END := 0.95
const MONSTER_SPEEDUP := 0.35    # 끝날 때는 처음보다 35% 빨라진다
const LOG_START_TIME := 20.0     # 장작불이 나오기 시작하는 시간(초)
const LOG_CHANCE := 0.25
