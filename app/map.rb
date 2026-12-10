# backtick_javascript: true
require 'opal'

class AdventureMap
  TILE_SIZE = 32
  MAP = [
    [1, 1, 1, 1, 1, 1, 1, 1, 1],
    [1, 0, 0, 0, 1, 0, 0, 0, 1],
    [1, 0, 1, 0, 1, 0, 1, 0, 1],
    [1, 0, 1, 0, 0, 0, 1, 0, 1],
    [1, 0, 1, 1, 1, 0, 1, 0, 1],
    [1, 0, 0, 0, 0, 0, 0, 0, 1],
    [1, 1, 1, 1, 1, 1, 1, 1, 1]
  ]
  TILE_COLORS = ["#e8d9ad", "#394453"]

  def initialize(canvas)
    @context = `#{canvas}.getContext('2d')`
    @x = 1
    @y = 1
  end

  def draw
    MAP.each_with_index do |row, y|
      row.each_with_index do |tile, x|
        draw_tile(x, y, TILE_COLORS[tile])
      end
    end

    draw_tile(@x, @y, "#185abc", 6)
  end

  def draw_tile(x, y, color, padding = 0)
    left = x * TILE_SIZE + padding
    top = y * TILE_SIZE + padding
    size = TILE_SIZE - padding * 2
    `#{@context}.fillStyle = #{color}`
    `#{@context}.fillRect(#{left}, #{top}, #{size}, #{size})`
  end
end
