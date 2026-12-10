# backtick_javascript: true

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

  def heal(amount)
    @hp += amount
    @hp = @max_hp if @hp > @max_hp
  end
end

class Monster
  attr_reader :name, :hp, :max_hp, :power

  def initialize(name, hp, power)
    @name = name
    @hp = hp
    @max_hp = hp
    @power = power
  end

  def receive_damage(amount)
    @hp -= amount
    @hp = 0 if @hp < 0
  end
end

ARROW_DIRECTIONS = {
  "ArrowUp" => [0, -1],
  "ArrowDown" => [0, 1],
  "ArrowLeft" => [-1, 0],
  "ArrowRight" => [1, 0]
}

@log_area = `document.getElementById('log-area')`
@button = `document.getElementById('action-button')`
@battle_area = `document.getElementById('battle-area')`
@attack_button = `document.getElementById('attack-btn')`
@heal_button = `document.getElementById('heal-btn')`
@player_name_input = `document.getElementById('player-name')`
@enemy_hp_span = `document.getElementById('enemy-hp')`
@hp_bar = `document.getElementById('enemy-hp-bar')`
@flash_panel = `document.getElementById('flash-panel')`
@player_area = `document.getElementById('player-area')`
@player_hp_bar = `document.getElementById('player-hp-bar')`
@player_hp_span = `document.getElementById('player-hp')`
@map_canvas = `document.getElementById('adventure-map')`
@map_status = `document.getElementById('map-status')`
@map = AdventureMap.new(@map_canvas)
@map.draw
@phase = :ready

def show_map_status(message)
  `#{@map_status}.textContent = #{message}`
end

# 名前を含むメッセージも、HTMLではなく文字として表示する。
def append_log(message)
  line = `document.createElement('div')`
  `#{line}.textContent = #{message}`
  `#{@log_area}.appendChild(#{line})`
  `#{@log_area}.scrollTop = #{@log_area}.scrollHeight`
end

def update_enemy_display(enemy)
  percentage = (enemy.hp.to_f / enemy.max_hp * 100).to_i
  label = "#{enemy.name} (HP: #{enemy.hp})"
  color = percentage < 30 ? "red" : "#4caf50"
  `#{@enemy_hp_span}.textContent = #{label}`
  `#{@hp_bar}.style.width = #{percentage} + "%"`
  `#{@hp_bar}.style.backgroundColor = #{color}`
end

def update_player_display
  percent = (@player.hp.to_f / @player.max_hp * 100).to_i
  `#{@player_hp_bar}.style.width = #{percent} + "%"`
  `#{@player_hp_span}.textContent = #{@player.hp}`

  if percent <= 20
    `#{@player_area}.classList.add('danger-state')`
    `#{@player_hp_bar}.classList.add('bar-danger')`
  else
    `#{@player_area}.classList.remove('danger-state')`
    `#{@player_hp_bar}.classList.remove('bar-danger')`
  end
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
  min_damage = [(@enemy.power * 0.6).to_i, 3].max
  damage = rand(min_damage..@enemy.power)
  @player.receive_damage(damage)
  update_player_display
  append_log("#{@enemy.name}のはんげき！#{@player.name}は#{damage}のダメージを受けた！")

  if @player.hp == 0
    @phase = :game_over
    append_log("GAME OVER...")
    show_map_status("ゲームオーバー。「冒険を始める・リセット」でやり直せます。")
  end
end

def set_commands_disabled(disabled)
  `#{@attack_button}.disabled = #{disabled}`
  `#{@heal_button}.disabled = #{disabled}`
end

def wait_for_enemy_turn
  set_commands_disabled(true)
  @enemy_timer = `setTimeout(function() {`
    @enemy_timer = nil
    enemy_turn
    set_commands_disabled(false) if @player.hp > 0
  `}, 800)`
end

def start_battle
  @phase = :battle
  @enemy = Monster.new("スライム", 26, 8)
  update_enemy_display(@enemy)
  `#{@log_area}.textContent = ""`
  append_log("#{@enemy.name}があらわれた！")
  show_map_status("スライムとのバトルが始まりました。")
  `#{@battle_area}.hidden = false`
  set_commands_disabled(false)
  `#{@attack_button}.focus()`
end

def finish_battle
  @map.defeat_enemy
  @phase = :map
  set_commands_disabled(true)
  `#{@battle_area}.hidden = true`
  show_map_status("#{@enemy.name}をたおした！ 緑の出口へ向かいましょう。")
  `#{@map_canvas}.focus()`
end

def move_on_map(dx, dy)
  return unless @phase == :map
  return unless @map.move(dx, dy)

  if @map.encounter?
    start_battle
  elsif @map.at_exit?
    check_exit
  end
end

def check_exit
  if @map.enemy_defeated?
    @phase = :cleared
    show_map_status("ゲームクリア！ #{@player.name}は迷路をぬけ出した！")
    `#{@button}.focus()`
  else
    show_map_status("出口は閉じています。赤いマスのスライムを倒しましょう。")
  end
end

`#{@map_canvas}.addEventListener('keydown', function(event) {`
  key = `event.key`
  direction = ARROW_DIRECTIONS[key]

  if direction
    `event.preventDefault()`
    move_on_map(*direction)
  end
`})`

`#{@attack_button}.addEventListener('click', function() {`
  attack(@player, @enemy, 5, 15)

  if @enemy.hp > 0
    wait_for_enemy_turn
  else
    finish_battle
  end
`})`

`#{@heal_button}.addEventListener('click', function() {`
  previous_hp = @player.hp
  @player.heal(rand(8..15))
  update_player_display
  append_log("#{@player.name}は#{@player.hp - previous_hp}かいふくした！")
  wait_for_enemy_turn
`})`

`#{@button}.addEventListener('click', function() {`
  name = `#{@player_name_input}.value.trim()`

  if name.empty?
    show_map_status("名前を入力してください！")
  else
    if @enemy_timer
      `clearTimeout(#{@enemy_timer})`
      @enemy_timer = nil
    end

    @player = Player.new(name)
    @map = AdventureMap.new(@map_canvas)
    @map.draw
    @phase = :map
    update_player_display
    set_commands_disabled(true)
    `#{@battle_area}.hidden = true`
    show_map_status("#{@player.name}の冒険が始まりました。スライムを倒して出口を目指しましょう。")
    `#{@map_canvas}.focus()`
  end
`})`
