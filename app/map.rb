# backtick_javascript: true
require 'opal'

class AdventureMap
  TILE_SIZE = 32
  MAP = [
    [1, 1, 1, 1, 1, 1, 1, 1, 1],
    [1, 0, 0, 0, 1, 0, 0, 3, 1],
    [1, 0, 1, 0, 1, 0, 1, 0, 1],
    [1, 0, 1, 0, 0, 2, 1, 0, 1],
    [1, 0, 1, 1, 1, 0, 1, 0, 1],
    [1, 0, 0, 0, 0, 0, 0, 0, 1],
    [1, 1, 1, 1, 1, 1, 1, 1, 1]
  ]
  TILE_COLORS = ["#e8d9ad", "#394453", "#b9442d", "#237447"]

  def initialize(canvas)
    @context = `#{canvas}.getContext('2d')`
    @x = 1
    @y = 1
    @enemy_defeated = false
  end

  def draw
    MAP.each_with_index do |row, y|
      row.each_with_index do |tile, x|
        tile = 0 if tile == 2 && @enemy_defeated
        draw_tile(x, y, TILE_COLORS[tile])
      end
    end

    draw_tile(@x, @y, "#185abc", 6)
  end

  def encounter?
    MAP[@y][@x] == 2 && !@enemy_defeated
  end

  def defeat_enemy
    @enemy_defeated = true
    draw
  end

  def enemy_defeated?
    @enemy_defeated
  end

  def at_exit?
    MAP[@y][@x] == 3
  end

  def move(dx, dy)
    next_x = @x + dx
    next_y = @y + dy

    return false unless next_y.between?(0, MAP.length - 1)

    row = MAP[next_y]
    return false unless next_x.between?(0, row.length - 1)
    return false if row[next_x] == 1

    @x = next_x
    @y = next_y
    draw
    true
  end

  def draw_tile(x, y, color, padding = 0)
    left = x * TILE_SIZE + padding
    top = y * TILE_SIZE + padding
    size = TILE_SIZE - padding * 2
    `#{@context}.fillStyle = #{color}`
    `#{@context}.fillRect(#{left}, #{top}, #{size}, #{size})`
  end
end
