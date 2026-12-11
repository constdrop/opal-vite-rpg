# 第5回　クラスとオブジェクトで敵を作る

名前とHPをひとまとまりに扱う `Monster` クラスを作ります。`Player` クラスにはプレイヤーの名前を持たせます。オートバトルと必殺技の操作は前回と同じです。

## 起動する

```powershell
git switch step/05
npm.cmd run dev
```

クラスと攻撃の処理は [app/main.rb](../app/main.rb) にあります。画面は [index.html](../index.html) です。

## 1. モンスターのクラスを読む

以下は `app/main.rb` にある `Monster` クラスです。`Monster.new` で新しいモンスターを作ると、そのモンスターの `initialize` が呼ばれます。クラスから作った一体を、オブジェクトやインスタンスと呼びます。

```ruby
class Monster
  attr_reader :name, :hp

  def initialize(name, hp)
    @name = name
    @hp = hp
  end

  def receive_damage(amount)
    @hp -= amount
    @hp = 0 if @hp < 0
  end
end
```

`attr_reader :name, :hp` により、外から `enemy.name` や `enemy.hp` で値を読めます。HPを減らすときは `enemy.receive_damage(10)` のように呼びます。HPを0で止める処理は、どのモンスターにも共通です。

`initialize` の引数 `hp` は作ったときに受け取る値です。`@hp` はその一体が持ち続ける現在のHPです。たとえばHP30の敵とHP50の敵を作って、HP30の敵だけが10のダメージを受けると、2体のHPはそれぞれ20と50になります。どちらも同じ `Monster` クラスから作られます。

## 2. 敵を入れ替えて戦う

バトルの開始時に、入力した `name` を使ってプレイヤーを作ります。敵の名前に `@enemy_count` の値を入れると、1体目は「スライム1」になります。

```ruby
    @player = Player.new(name)
    @enemy_count = 1
    @enemy = Monster.new("スライム#{@enemy_count}", 30)
```

次の敵が出るときは、新しいモンスターを作って同じ `@enemy` に入れます。タイマーや必殺技ボタンは `@enemy` を読んで、その時点の敵に攻撃します。

`attack(@player, @enemy, 5, 15)` は、攻撃するプレイヤーと攻撃を受ける敵を引数で受け取ります。メソッドの中では `target.receive_damage(damage)` で相手のHPを減らし、`player.name` と `target.name` を使ってログを作ります。

## 動作チェック

1. バトルを始め、ログに「スライム1」が出ることを確かめます。
2. 敵を倒すごとに「スライム2」「スライム3」が現れ、HPが50、60に切り替わります。
3. 必殺技でも、そのとき戦っている敵のHPが減ります。

## チャレンジ

- **ドラゴンを登場させる**　`Monster.new` に渡す名前とHPを変えて、1体目を自分で考えた敵にしましょう。戦闘ログと敵のHP表示に反映されるか確かめます。
- **敵が自己紹介する**　`Monster` に、その敵の名前を使って自己紹介を作るメソッドを追加してみましょう。敵が登場したときにログに表示します。
