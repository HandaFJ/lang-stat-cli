# frozen_string_literal: true

module LangStat
  class Error < StandardError; end

  class InvalidPathError < Error; end
  class InvalidOptionError < Error; end
  class PermissionDeniedError < Error; end
end