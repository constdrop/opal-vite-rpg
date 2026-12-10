# 第7回　ボタンでターン制バトルを進める

「こうげき」を押すと勇者が攻撃し、敵にHPが残っていれば0.8秒後に反撃します。勇者のHPが0ならゲームオーバー、敵のHPが0なら勝利です。

## 起動する

```powershell
git switch step/07
npm.cmd run dev
```

[app/main.rb](../app/main.rb) に攻撃と反撃の処理があり、[index.html](../index.html) に勇者のHP表示とコマンドボタンがあります。

## 1. 勇者にもHPを持たせる

`Player` の `initialize` で `@max_hp` に50を入れ、`@hp` を満タンにします。`Monster` と同じように `receive_damage` でHPを減らし、0で止めます。敵の反撃では `@player.receive_damage(damage)` を呼び、そのあとで勇者のHP表示を更新します。

## 2. 攻撃と反撃を1回ずつ行う

攻撃ボタンを押したときに `attack` を呼びます。敵が生きていれば、次の `wait_for_enemy_turn` で反撃を予約します。`disabled` を `true` にするとボタンが無効になり、`false` にすると押せるようになります。

```ruby
def wait_for_enemy_turn
  `#{@attack_button}.disabled = true`
  @enemy_timer = `setTimeout(function() {`
    @enemy_timer = nil
    enemy_turn
    `#{@attack_button}.disabled = false` if @player.hp > 0
  `}, 800)`
end
```

## 3. リセットで反撃の予約も取り消す

「冒険の準備（リセット）」を押すと、`clearTimeout` で前のバトルの反撃予約を取り消します。そのあと勇者と敵を作り直し、HPとボタンの表示を更新します。勝利やゲームオーバーでコマンドが消えたあとも、同じボタンで再開できます。

## 動作チェック

1. 名前を入れて「冒険の準備（リセット）」を押します。勇者のHPは50、敵のHPは30です。
2. 「こうげき」を連打します。勇者が1回攻撃し、敵が生きていれば0.8秒後に1回反撃して、またボタンが押せるようになります。
3. 反撃を待っている途中にリセットします。新しい勇者のHPが50のまま保たれることを確かめます。
4. どちらかのHPが0になるまで戦います。勝利またはゲームオーバーの表示が出て、コマンドが消えます。
