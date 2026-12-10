# backtick_javascript: true
require 'opal'

class Player
  attr_reader :name, :hp, :max_hp

  def initialize(name)
    @name = name
    @max_hp = 50
    @hp = @max_hp
  end

  def receive_damage(amount)
    @hp -= amount
    @hp = 0 if @hp < 0
  end
end

class Monster
  attr_reader :name, :hp, :max_hp

  def initialize(name, hp)
    @name = name
    @hp = hp
    @max_hp = hp
  end

  def receive_damage(amount)
    @hp -= amount
    @hp = 0 if @hp < 0
  end
end

@log_area = `document.getElementById('log-area')`
@button = `document.getElementById('action-button')`
@command_menu = `document.getElementById('command-menu')`
@attack_button = `document.getElementById('attack-btn')`
@player_name_input = `document.getElementById('player-name')`
@enemy_hp_span = `document.getElementById('enemy-hp')`
@hp_bar = `document.getElementById('enemy-hp-bar')`
@flash_panel = `document.getElementById('flash-panel')`
@player_hp_bar = `document.getElementById('player-hp-bar')`
@player_hp_span = `document.getElementById('player-hp')`

# 名前を含むメッセージも、HTMLではなく文字として表示する。
def append_log(message)
  line = `document.createElement('div')`
  `#{line}.textContent = #{message}`
  `#{@log_area}.appendChild(#{line})`
  `#{@log_area}.scrollTop = #{@log_area}.scrollHeight`
end

def update_enemy_display(enemy)
  percentage = (enemy.hp.to_f / enemy.max_hp * 100).to_i
  color = percentage < 30 ? "red" : "#4caf50"
  `#{@enemy_hp_span}.textContent = #{enemy.hp}`
  `#{@hp_bar}.style.width = #{percentage} + "%"`
  `#{@hp_bar}.style.backgroundColor = #{color}`
end

def update_player_display
  percent = (@player.hp.to_f / @player.max_hp * 100).to_i
  `#{@player_hp_bar}.style.width = #{percent} + "%"`
  `#{@player_hp_span}.textContent = #{@player.hp}`
end

def attack(player, target, min, max)
  damage = rand(min..max)
  target.receive_damage(damage)
  update_enemy_display(target)

  `#{@flash_panel}.style.opacity = 0.5`
  `setTimeout(function() { #{@flash_panel}.style.opacity = 0 }, 100)`

  append_log("#{player.name}の攻撃！#{target.name}に#{damage}のダメージ！")
end

def enemy_turn
  damage = rand(5..15)
  @player.receive_damage(damage)
  update_player_display
  append_log("#{@enemy.name}のはんげき！#{@player.name}は#{damage}のダメージを受けた！")

  if @player.hp == 0
    append_log("GAME OVER...")
    `#{@command_menu}.style.display = 'none'`
  end
end

def wait_for_enemy_turn
  `#{@attack_button}.disabled = true`
  @enemy_timer = `setTimeout(function() {`
    @enemy_timer = nil
    enemy_turn
    `#{@attack_button}.disabled = false` if @player.hp > 0
  `}, 800)`
end

`#{@attack_button}.addEventListener('click', function() {`
  attack(@player, @enemy, 5, 15)

  if @enemy.hp > 0
    wait_for_enemy_turn
  else
    append_log("#{@enemy.name}をたおした！")
    `#{@attack_button}.disabled = true`
    `#{@command_menu}.style.display = 'none'`
  end
`})`

`#{@button}.addEventListener('click', function() {`
  name = `#{@player_name_input}.value.trim()`

  if name.empty?
    `#{@log_area}.textContent = "名前を入力してください！"`
  else
    if @enemy_timer
      `clearTimeout(#{@enemy_timer})`
      @enemy_timer = nil
    end

    `#{@log_area}.textContent = ""`
    append_log("--- 冒険スタート！ ---")
    @player = Player.new(name)
    @enemy = Monster.new("スライム", 30)
    update_enemy_display(@enemy)
    update_player_display
    `#{@attack_button}.disabled = false`
    `#{@command_menu}.style.display = 'flex'`
  end
`})`
