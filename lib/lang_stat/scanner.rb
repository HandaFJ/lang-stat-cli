# frozen_string_literal: true

require "find"

module LangStat
  class Scanner
    Result = Struct.new(:rows, :total, :by_count, keyword_init: true)

    def initialize(ignore:, top:, by_count:)
      raise InvalidOptionError, "--top には 1 以上の数値を指定してください。" if top.nil? || top < 1

      @ignore = ignore.flat_map { |d| d.split(",") }
      @top = top
      @by_count = by_count
    end

    def scan(path)
      validate_path!(path)

      totals = Hash.new(0)
      grand_total = 0

      Find.find(path) do |entry|
        basename = File.basename(entry)

        if File.directory?(entry) && @ignore.include?(basename)
          Find.prune
          next
        end

        next unless File.file?(entry)

        ext = normalize_ext(entry)
        weight = @by_count ? 1 : File.size(entry)

        totals[ext] += weight
        grand_total += weight
      end

      return nil if grand_total.zero?

      sorted = totals.sort_by { |_, v| -v }
      rows = sorted.first(@top).map { |ext, val| [ext, (val.to_f / grand_total) * 100.0, val] }

      other_total = sorted.drop(@top).sum { |_, v| v }
      rows << ["Other", (other_total.to_f / grand_total) * 100.0, other_total] if other_total.positive?

      Result.new(rows: rows, total: grand_total, by_count: @by_count)
    rescue Errno::EACCES => e
      raise PermissionDeniedError, "アクセス権限がありません: #{e.message}"
    end

    private

    def validate_path!(path)
      raise InvalidPathError, "パス '#{path}' が見つかりません。" unless File.exist?(path)
      raise InvalidPathError, "'#{path}' はディレクトリではありません。" unless File.directory?(path)
      raise PermissionDeniedError, "ディレクトリ '#{path}' を読み取る権限がありません。" unless File.readable?(path)
    end

    def normalize_ext(filepath)
      ext = File.extname(filepath).downcase
      return ext unless ext.empty?

      File.basename(filepath)
    end
  end
end