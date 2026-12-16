# frozen_string_literal: true

module LangStat
  class CLI < Thor
    default_command :stats

    # Thor自体のコマンド/オプション解析エラー時も終了コード1で終わらせる
    def self.exit_on_failure?
      true
    end

    desc "stats [PATH]", "指定した階層（デフォルトはカレント）の拡張子割合を表示します"
    option :by_count, type: :boolean, default: false, desc: "バイト数ではなくファイル数で集計する"
    option :ignore, type: :array, default: %w[.git node_modules vendor tmp log], desc: "除外するディレクトリ名"
    option :top, type: :numeric, default: 8, desc: "上位N件を表示し、残りをOtherにまとめる"
    option :verbose, type: :boolean, default: false, desc: "エラー発生時に詳細なスタックトレースを表示する"

    def stats(path = ".")
      scanner = Scanner.new(
        ignore: options[:ignore],
        top: options[:top],
        by_count: options[:by_count]
      )
      result = scanner.scan(path)

      unless result
        puts "対象となるファイルが見つかりませんでした。"
        return
      end

      Renderer.new.render(result)
    rescue LangStat::Error => e
      handle_error(e)
    rescue StandardError => e
      handle_error(e, unexpected: true)
    end

    no_commands do
      def handle_error(error, unexpected: false)
        prefix = unexpected ? "Unexpected Error" : "Error"
        warn "#{prefix}: #{error.message}"
        warn error.backtrace.join("\n") if options[:verbose] && error.backtrace
        exit 1
      end
    end
  end
end