Dưới đây là **plan build Game Core tái sử dụng** cho nhóm game:

* Casual
* Hyper-casual
* Puzzle
* Card
* Card Sort Puzzle
* Block Puzzle
* Memory Card
* Merge Card

Mục tiêu: **viết 1 core dùng chung**, sau này mỗi game chỉ cần thay `rules`, `level`, `assets`, `UI theme`.

---

# 1. Mục tiêu Game Core

Core này phải giải quyết được các phần dùng chung:

| Nhóm         | Chức năng                                |
| ------------ | ---------------------------------------- |
| Game Engine  | loop, input, animation, scene            |
| Level System | mở khóa màn, config level, win/lose      |
| Economy      | coin, gem, energy, booster               |
| Reward       | daily reward, chest, x2 reward           |
| Ads          | rewarded ads, interstitial ads           |
| Save Data    | tiến độ người chơi                       |
| Audio        | nhạc nền, sound effect                   |
| Analytics    | log level start/win/fail/ads             |
| UI Common    | popup, button, dialog, loading           |
| Game Rules   | interface để mỗi game tự định nghĩa luật |

---

# 2. Kiến trúc tổng thể

```txt
lib/
  main.dart
  app.dart

  core/
    engine/
    gameplay/
    economy/
    reward/
    ads/
    audio/
    analytics/
    storage/
    config/
    theme/
    ui/
    utils/

  games/
    card_sort/
    block_puzzle/
    memory_card/
    merge_card/

  features/
    home/
    level_map/
    collection/
    shop/
    settings/
    profile/
```

Cách chia này tốt vì:

* `core/` dùng lại cho mọi game.
* `games/` chứa logic riêng từng game.
* `features/` là màn hình app: home, shop, collection, settings.
* Sau này thêm game mới không đụng nhiều vào core.

---

# 3. Cấu trúc chi tiết

## 3.1. Core Engine

```txt
core/engine/
  base_game.dart
  game_scene.dart
  game_state.dart
  game_command.dart
  input_controller.dart
  animation_controller.dart
  game_lifecycle.dart
```

Nhiệm vụ:

| File                        | Vai trò                                            |
| --------------------------- | -------------------------------------------------- |
| `base_game.dart`            | Base class cho mọi game Flame                      |
| `game_scene.dart`           | Quản lý scene: loading, playing, pause, result     |
| `game_state.dart`           | Trạng thái chung: idle, playing, paused, win, lose |
| `game_command.dart`         | Undo, hint, shuffle, restart                       |
| `input_controller.dart`     | Xử lý tap, drag, drop                              |
| `animation_controller.dart` | Quản lý animation chung                            |
| `game_lifecycle.dart`       | onStart, onPause, onResume, onExit                 |

---

## 3.2. Gameplay Core

```txt
core/gameplay/
  game_rules.dart
  level_config.dart
  level_manager.dart
  move_result.dart
  score_manager.dart
  combo_manager.dart
  difficulty_manager.dart
```

Interface quan trọng nhất:

```dart
abstract class GameRules<TState, TMove> {
  TState createInitialState(LevelConfig level);

  bool canMove(TState state, TMove move);

  TState applyMove(TState state, TMove move);

  bool isWin(TState state);

  bool isLose(TState state);

  int calculateScore(TState state);
}
```

Mỗi game sẽ implement interface này.

Ví dụ:

```txt
CardSortRules implements GameRules<CardSortState, CardMove>
BlockPuzzleRules implements GameRules<BlockPuzzleState, BlockMove>
MemoryCardRules implements GameRules<MemoryState, MemoryMove>
```

Đây là phần quan trọng nhất để core tái sử dụng tốt.

---

## 3.3. Economy Core

```txt
core/economy/
  wallet.dart
  currency_type.dart
  coin_service.dart
  gem_service.dart
  energy_service.dart
  booster_service.dart
  inventory_service.dart
```

Các loại tiền/tài nguyên nên có:

| Loại      | Dùng để làm gì                  |
| --------- | ------------------------------- |
| Coin      | Mua booster, mở chest nhỏ       |
| Gem       | Tiền premium, mua item đặc biệt |
| Energy    | Giới hạn lượt chơi nếu muốn     |
| Booster   | Hint, Undo, Shuffle, Extra Slot |
| Card Pack | Mở collection                   |

Model:

```dart
enum CurrencyType {
  coin,
  gem,
  energy,
}
```

```dart
class Wallet {
  final int coin;
  final int gem;
  final int energy;

  const Wallet({
    required this.coin,
    required this.gem,
    required this.energy,
  });
}
```

---

## 3.4. Reward Core

```txt
core/reward/
  reward.dart
  reward_type.dart
  reward_service.dart
  daily_reward_service.dart
  chest_service.dart
  level_reward_calculator.dart
```

Reward dùng chung:

| Reward     | Nguồn                |
| ---------- | -------------------- |
| Coin       | Qua màn              |
| Gem        | Daily / event        |
| Booster    | Chest / ads          |
| Card Pack  | Qua màn boss / daily |
| Extra Life | Ads                  |
| X2 Reward  | Rewarded ads         |

Model:

```dart
enum RewardType {
  coin,
  gem,
  energy,
  booster,
  cardPack,
}
```

```dart
class Reward {
  final RewardType type;
  final int amount;
  final String? itemId;

  const Reward({
    required this.type,
    required this.amount,
    this.itemId,
  });
}
```

---

## 3.5. Ads Core

```txt
core/ads/
  ads_service.dart
  rewarded_ads_service.dart
  interstitial_ads_service.dart
  ads_placement.dart
  ads_policy.dart
```

Placement nên chuẩn hóa ngay từ đầu:

```dart
enum AdsPlacement {
  levelCompleteX2Reward,
  revive,
  getBooster,
  dailyRewardX2,
  openChest,
  afterLevelInterstitial,
}
```

Luồng ads:

```txt
User action
  ↓
Check placement
  ↓
Show rewarded / interstitial
  ↓
On success
  ↓
Grant reward
  ↓
Log analytics
```

Quy tắc nên dùng:

| Ads          | Khi nào hiện                                         |
| ------------ | ---------------------------------------------------- |
| Rewarded     | Người chơi chủ động bấm                              |
| Interstitial | Sau mỗi 3–5 màn                                      |
| Banner       | Chỉ dùng ở Home/Shop, không đặt trong gameplay chính |

---

## 3.6. Storage Core

```txt
core/storage/
  local_storage.dart
  save_data.dart
  progress_storage.dart
  settings_storage.dart
  secure_storage.dart
```

Dữ liệu cần lưu:

| Data            | Ví dụ                          |
| --------------- | ------------------------------ |
| Progress        | level hiện tại, level đã thắng |
| Wallet          | coin, gem, energy              |
| Booster         | số lượng hint/undo/shuffle     |
| Collection      | card đã mở                     |
| Settings        | sound, music, language         |
| Daily           | ngày nhận reward cuối          |
| Analytics cache | event chưa gửi nếu offline     |

Có thể dùng:

```txt
Hive hoặc Isar
```

Tôi nghiêng về **Hive** cho MVP vì đơn giản, nhanh, đủ dùng.

---

## 3.7. Audio Core

```txt
core/audio/
  audio_service.dart
  bgm_service.dart
  sfx_service.dart
  audio_assets.dart
```

Sound dùng chung:

| SFX   | Khi nào        |
| ----- | -------------- |
| tap   | bấm nút        |
| drag  | kéo card/block |
| drop  | thả đúng       |
| error | move sai       |
| coin  | nhận coin      |
| win   | qua màn        |
| lose  | thua           |
| chest | mở rương       |

---

## 3.8. Analytics Core

```txt
core/analytics/
  analytics_service.dart
  analytics_event.dart
  level_analytics.dart
  ads_analytics.dart
  economy_analytics.dart
```

Event bắt buộc:

```txt
app_open
level_start
level_complete
level_fail
booster_used
rewarded_ad_show
rewarded_ad_complete
interstitial_show
coin_earned
coin_spent
daily_reward_claimed
chest_opened
```

Ví dụ:

```dart
analytics.logLevelStart(
  gameId: 'card_sort',
  level: 12,
);
```

---

# 4. Game Module Structure

Mỗi game nên theo format giống nhau.

```txt
games/card_sort/
  card_sort_game.dart
  card_sort_rules.dart
  card_sort_state.dart
  card_sort_move.dart
  card_sort_level_config.dart
  card_sort_components/
    card_component.dart
    slot_component.dart
    deck_component.dart
  card_sort_assets.dart
```

Ví dụ với `CardSort`:

| File                          | Vai trò                     |
| ----------------------------- | --------------------------- |
| `card_sort_game.dart`         | Màn chơi chính              |
| `card_sort_rules.dart`        | Luật thắng/thua             |
| `card_sort_state.dart`        | State của bàn chơi          |
| `card_sort_move.dart`         | Move: kéo card A vào slot B |
| `card_sort_level_config.dart` | Config level                |
| `card_component.dart`         | Component lá bài            |
| `slot_component.dart`         | Ô chứa bài                  |

---

# 5. Phase build core

## Phase 1 — Foundation Core

Mục tiêu: dựng khung app và core nền.

```txt
- Setup Flutter project
- Add Flame
- Setup folder architecture
- Tạo BaseGame
- Tạo GameRules interface
- Tạo LevelConfig
- Tạo GameState
- Tạo LocalStorage
- Tạo AudioService mock
- Tạo AnalyticsService mock
```

Output:

```txt
App chạy được.
Có Home → Play Demo Game.
Có base game scene.
Có interface rules.
```

---

## Phase 2 — Gameplay Core

Mục tiêu: core có thể chạy một game đơn giản.

```txt
- Tạo LevelManager
- Tạo ScoreManager
- Tạo MoveResult
- Tạo Win/Lose flow
- Tạo Pause/Resume/Restart
- Tạo Result Dialog
- Tạo Level Complete flow
```

Output:

```txt
Chơi được 1 game demo.
Qua màn được.
Restart được.
Pause được.
Lưu level progress được.
```

---

## Phase 3 — Economy + Reward

Mục tiêu: có coin, booster, reward.

```txt
- Wallet
- CoinService
- BoosterService
- RewardService
- DailyRewardService
- ChestService
- LevelRewardCalculator
```

Output:

```txt
Qua màn nhận coin.
Dùng booster được.
Nhận daily reward được.
Mở chest được.
```

---

## Phase 4 — Ads Core

Mục tiêu: gắn ads theo placement, nhưng ban đầu dùng mock.

```txt
- AdsService interface
- RewardedAdsService
- InterstitialAdsService
- AdsPlacement
- AdsPolicy
- MockAdsService
```

Output:

```txt
Bấm x2 reward gọi rewarded ads mock.
Bấm revive gọi rewarded ads mock.
Sau vài màn hiện interstitial mock.
```

Sau đó mới gắn thật:

```txt
google_mobile_ads
```

---

## Phase 5 — UI Core

Mục tiêu: có bộ UI tái sử dụng.

```txt
core/ui/
  app_button.dart
  coin_bar.dart
  energy_bar.dart
  booster_button.dart
  reward_popup.dart
  level_complete_dialog.dart
  level_fail_dialog.dart
  daily_reward_dialog.dart
  chest_open_dialog.dart
```

Output:

```txt
Các game dùng chung UI.
Không viết lại popup nhiều lần.
```

---

## Phase 6 — Build Game Đầu Tiên: Card Sort Puzzle

Mục tiêu: dùng core để tạo game đầu tiên.

```txt
- CardSortState
- CardSortMove
- CardSortRules
- CardSortLevelConfig
- CardComponent
- SlotComponent
- Drag/drop
- Win condition
- 50 level đầu
```

Output:

```txt
Game Card Sort Puzzle chơi được 50 level.
Có coin, booster, ads mock, daily reward.
```

---

## Phase 7 — Collection System

Mục tiêu: thêm card collection để tăng retention.

```txt
features/collection/
  collection_page.dart
  card_album_page.dart
  card_detail_dialog.dart

core/collection/
  collection_item.dart
  collection_service.dart
  card_pack_service.dart
  rarity.dart
```

Rarity:

```dart
enum Rarity {
  common,
  rare,
  epic,
  legendary,
}
```

Output:

```txt
Qua màn nhận card pack.
Mở pack ra card.
Card lưu vào album.
Trùng card chuyển thành coin/shard.
```

---

## Phase 8 — Remote Config + Balance

Mục tiêu: chỉnh reward/ads/level mà không cần update app.

```txt
core/config/
  remote_config_service.dart
  game_balance_config.dart
  ads_config.dart
  economy_config.dart
```

Các config nên remote được:

```txt
- coin reward mỗi level
- tần suất interstitial
- giá booster
- daily reward
- chest reward
- difficulty curve
```

---

# 6. Thứ tự build tốt nhất

Theo tôi nên làm đúng thứ tự này:

```txt
1. Flutter project architecture
2. Base Game Core
3. GameRules interface
4. Demo game cực đơn giản
5. Level system
6. Save progress
7. Reward + coin
8. Booster
9. Ads mock
10. UI popup dùng chung
11. Card Sort Puzzle thật
12. Collection system
13. Google Ads thật
14. Analytics
15. Remote config
```

Không nên gắn ads, Firebase, backend quá sớm. Trước tiên phải có **core gameplay ổn**.

---

# 7. MVP đầu tiên nên build

## MVP: Card Sort Puzzle

### Gameplay

```txt
Người chơi kéo card vào đúng slot.
Card có màu / icon / số.
Mỗi level có số slot giới hạn.
Sắp đúng toàn bộ card thì thắng.
Sai rule thì không cho drop.
```

### Core loop

```txt
Start Level
  ↓
Player drag/drop card
  ↓
Check move
  ↓
Update board
  ↓
Check win/lose
  ↓
Show reward
  ↓
Next level
```

### Booster

| Booster    | Công dụng           |
| ---------- | ------------------- |
| Undo       | Quay lại nước trước |
| Hint       | Gợi ý nước đi       |
| Shuffle    | Xáo bài             |
| Extra Slot | Thêm 1 slot tạm     |

### Monetization

| Tình huống           | Ads          |
| -------------------- | ------------ |
| Nhận x2 coin         | Rewarded     |
| Lấy booster miễn phí | Rewarded     |
| Thua màn, chơi tiếp  | Rewarded     |
| Sau 3–5 level        | Interstitial |

---

# 8. Interface core nên có ngay từ đầu

## Game Rules

```dart
abstract class GameRules<TState, TMove> {
  TState createInitialState(LevelConfig level);

  bool canMove(TState state, TMove move);

  TState applyMove(TState state, TMove move);

  bool isWin(TState state);

  bool isLose(TState state);

  int calculateScore(TState state);
}
```

## Game Controller

```dart
class GameController<TState, TMove> {
  final GameRules<TState, TMove> rules;

  TState state;

  GameController({
    required this.rules,
    required this.state,
  });

  bool handleMove(TMove move) {
    if (!rules.canMove(state, move)) {
      return false;
    }

    state = rules.applyMove(state, move);

    if (rules.isWin(state)) {
      onWin();
    } else if (rules.isLose(state)) {
      onLose();
    }

    return true;
  }

  void onWin() {}

  void onLose() {}
}
```

## Level Config

```dart
class LevelConfig {
  final String id;
  final String gameId;
  final int levelNumber;
  final int difficulty;
  final Map<String, dynamic> data;

  const LevelConfig({
    required this.id,
    required this.gameId,
    required this.levelNumber,
    required this.difficulty,
    required this.data,
  });
}
```

---

# 9. Data level nên dùng JSON

Ví dụ `card_sort_level_001.json`:

```json
{
  "id": "card_sort_001",
  "gameId": "card_sort",
  "levelNumber": 1,
  "difficulty": 1,
  "data": {
    "slotCount": 4,
    "cards": [
      { "id": "c1", "color": "red", "value": 1 },
      { "id": "c2", "color": "red", "value": 2 },
      { "id": "c3", "color": "blue", "value": 1 },
      { "id": "c4", "color": "blue", "value": 2 }
    ],
    "winRule": "group_by_color"
  }
}
```

Dùng JSON có lợi:

* Dễ sinh level tự động.
* Dễ chỉnh level không cần sửa code.
* Sau này có thể tải level từ server.
* Dùng được cho nhiều game.

---

# 10. Tech stack chuẩn

| Phần             | Chọn                       |
| ---------------- | -------------------------- |
| Client           | Flutter                    |
| Game Engine      | Flame                      |
| Language         | Dart                       |
| State            | GetX hoặc Riverpod         |
| Local storage    | Hive                       |
| Ads              | Google Mobile Ads          |
| Analytics        | Firebase Analytics         |
| Config           | Firebase Remote Config     |
| Backend optional | Supabase                   |
| Asset            | SVG / PNG / Spine / Rive   |
| Audio            | flame_audio / audioplayers |

Với bạn, tôi chọn:

```txt
Flutter + Flame + GetX + Hive + Firebase
```

Lý do: bạn đã quen Flutter/GetX, làm nhanh hơn.

---

# 11. Rule quan trọng để core không bị rối

## Nên

```txt
- Core không phụ thuộc vào game cụ thể.
- Game cụ thể chỉ phụ thuộc vào core.
- Rule gameplay tách khỏi UI.
- Level đọc từ JSON.
- Ads gọi qua interface.
- Analytics gọi qua interface.
- Storage gọi qua repository/service.
```

## Không nên

```txt
- Không hard-code logic Card Sort vào core.
- Không gọi Google Ads trực tiếp trong gameplay.
- Không lưu data rải rác bằng SharedPreferences lung tung.
- Không để UI xử lý luật thắng/thua.
- Không để Flame component giữ toàn bộ business logic.
```

Nguyên tắc chính:

> **Component chỉ hiển thị và nhận input. Rule mới là nơi quyết định đúng/sai/thắng/thua.**

---

# 12. Roadmap thực tế

## Tuần 1: Core nền

```txt
- Setup project
- Base architecture
- BaseGame
- GameRules
- LevelConfig
- LocalStorage
- Demo game
```

## Tuần 2: Gameplay flow

```txt
- LevelManager
- GameController
- Win/Lose
- Pause/Resume
- Result dialog
- Save progress
```

## Tuần 3: Economy

```txt
- Wallet
- Coin
- Booster
- Reward
- Daily reward
- Chest
```

## Tuần 4: Card Sort MVP

```txt
- Card component
- Slot component
- Drag/drop
- CardSortRules
- 50 levels
- Booster
```

## Tuần 5: Ads + Analytics

```txt
- Ads mock
- Google Mobile Ads
- Firebase Analytics
- Event tracking
```

## Tuần 6: Polish

```txt
- Animation
- Sound
- Level balance
- UI polish
- Collection system basic
```

---

# 13. Kết luận

Plan tốt nhất là build theo hướng:

```txt
Game Core
  ↓
Reusable Gameplay Rules
  ↓
Economy / Reward / Ads
  ↓
Card Sort Puzzle MVP
  ↓
Collection + More Games
```

Tôi khuyên **không bắt đầu bằng nhiều game cùng lúc**. Hãy build core và test bằng **Card Sort Puzzle** trước. Khi core ổn, bạn có thể clone nhanh ra:

```txt
Block Puzzle
Memory Card
Merge Card
Tile Match
Number Sort
Color Sort
```

Nói gọn:
**core phải tách rule khỏi UI, level dùng JSON, ads/reward/storage đều đi qua service interface.** Đây là cách tái sử dụng tốt nhất.
