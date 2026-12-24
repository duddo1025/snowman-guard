class_name Config
extends RefCounted
## 게임 숫자 모음. 난이도나 손맛을 바꾸고 싶으면 여기만 고치면 된다.

# 화면과 맵
const SCREEN := Vector2(320, 180)  # 기본 크기. 실제 보이는 크기는 ScreenFit.size
const SNOW_HEIGHT := 56.0        # 화면 아래 눈밭의 높이 (터치 버튼 자리)
const FRAME := 1.0 / 30.0        # 30프레임 게임의 한 프레임(초)
const WORLD_WIDTH := 640.0
const GROUND_Y := 150.0          # 발이 닿는 땅의 높이
const CENTER_X := 320.0          # 눈사람이 서 있는 위치
const PLATFORMS: Array[Rect2] = [Rect2(166, 112, 88, 8), Rect2(386, 112, 88, 8)]

# 소리 크기 (데시벨: 0이 원래 크기, 작을수록 조용함)
const MUSIC_VOLUME := -3.0
const SFX_VOLUME := -10

# 플레이어 움직임
const PLAYER_SPEED := 105.0
const START_CROUCH := 0.08       # 출발 전 웅크리는 초
const ACCEL_TIME := 0.15         # 최고 속도까지 걸리는 초
const STOP_SLIDE := 0.3          # 멈출 때 미끄러지는 초
const GRAVITY := 900.0
const JUMP_SPEED := 300.0
const JUMP_GRACE := 0.1          # 조금 일찍/늦게 눌러도 점프가 되는 초

# 대시
const DASH_TIME := 0.18
const DASH_SPEED := 340.0
const DASH_COOLDOWN := 0.8
const GHOST_COUNT := 4           # 잔상 개수
const GHOST_INTERVAL := 0.04     # 잔상 간격(초)
const GHOST_LIFE := 0.24

# 플레이어 체력
const MAX_HEARTS := 3
const STUN_TIME := 3.0
const INVINCIBLE_TIME := 1.2

# 눈덩이
const THROW_WINDUP := 0.066      # 던지기 전 예비 동작
const THROW_SMEAR := 0.066       # 팔이 번져 보이는 순간
const THROW_FOLLOW := 0.1        # 던진 뒤 마무리 동작
const THROW_COOLDOWN := 0.32     # 다시 던질 때까지 걸리는 초
const SNOWBALL_SPEED := 200.0
const SNOWBALL_GRAVITY := 170.0  # 클수록 가까이만 닿는다
const SNOWBALL_DAMAGE := 10

# 1단계: 눈 모으기
const COLLECT_TIME := 30.0
const FLAKE_INTERVAL := 0.42
const FLAKE_SPEED_MIN := 45.0
const FLAKE_SPEED_MAX := 80.0

# 눈사람: 체력 = 기본 체력 + 모은 눈 x 눈 하나당 체력
const SNOWMAN_BASE_HP := 40
const HP_PER_SNOW := 2
const SNOWMAN_MEDIUM_AT := 12
const SNOWMAN_LARGE_AT := 28

# 2단계: 지키기
const SPAWN_INTERVAL_START := 2.8
const SPAWN_INTERVAL_END := 1.4
const MONSTER_SPEEDUP := 0.3     # 보스 직전에는 처음보다 30% 빨라진다
const LOG_START_TIME := 18.0
const LOG_CHANCE := 0.25

# 돌멩이
const ROCK_START_TIME := 9.0
const ROCK_INTERVAL_MIN := 8.0
const ROCK_INTERVAL_MAX := 13.0
const ROCK_SPEED := 125.0
const ROCK_WARNING := 0.8        # 굴러오기 전 느낌표가 깜빡이는 초

# 보스
const BOSS_TIME := 60.0          # 보스가 나오는 시간
const BOSS_HP := 300
const BOSS_FALL_DELAY := 1.0     # 경고가 뜨고 나서 떨어지기까지
const BOSS_FALL_TIME := 0.5
const BOSS_HOP := 26.0           # 한 번에 뛰는 거리
const BOSS_DAMAGE := 6
const BOSS_SHOCK_RANGE := 58.0   # 착지 충격파가 닿는 거리

# 경고 띠
const WARNING_BLINKS := 3
const WARNING_BLINK_TIME := 0.3  # 이 시간 동안 모두 깜빡인다
const WARNING_SPLIT := 70.0      # 갈라져 벌어지는 칸 수

# 카메라
const CAM_DELAY := 0.1           # 플레이어보다 늦게 따라오는 초
const CAM_WINDOW := 60.0         # 가운데에서 이만큼은 움직여도 카메라 고정
const CAM_LOOK_AHEAD := 14.0     # 가는 쪽을 더 보여주는 칸 수
const CAM_SPEED := 3.0           # 작을수록 카메라가 천천히 따라온다
const CAM_MAX_SPEED := 120.0     # 1초에 이 칸 수보다 빨리 움직이지 않는다
const CAM_HEIGHT := 0.2          # 발판에 올랐을 때 위로 따라가는 비율
const CAM_SHAKE := 0.45          # 화면 흔들림 세기 (0이면 끔)
const CAM_SHAKE_MAX := 3.0       # 아무리 큰 충격도 이 칸 수까지만 흔들린다
