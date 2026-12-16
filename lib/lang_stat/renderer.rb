# frozen_string_literal: true

module LangStat
  class Renderer
    BLOCKS = %w[█ ▓ ▒ ░].freeze
    BAR_WIDTH = 60

    def render(result)
      print_bar(result.rows)
      print_legend(result.rows, result.total, by_count: result.by_count)
    end

    private

    def print_bar(rows)
      bar = +""
      rows.each_with_index do |(_, pct, _), idx|
        len = (pct / 100.0 * BAR_WIDTH).round
        bar << (BLOCKS[idx % BLOCKS.length] * len)
      end

      puts "[#{bar[0, BAR_WIDTH].ljust(BAR_WIDTH, "·")}]"
    end

    def print_legend(rows, grand_total, by_count:)
      unit_label = by_count ? "files" : "bytes"
      puts ""
      rows.each do |ext, pct, val|
        puts format("  %-14s %5.1f%%  (%s %s)", ext, pct, format_num(val), unit_label)
      end
      puts "  #{"-" * 42}"
      puts format("  Total: %s %s", format_num(grand_total), unit_label)
    end

    def format_num(num)
      num.to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1,').reverse
    end
  end
end