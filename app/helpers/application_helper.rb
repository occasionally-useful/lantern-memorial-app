module ApplicationHelper
  def memorial_status(memorial)
    return 'complete' if memorial.biographies.exists?
    return 'ready' if memorial.memories.count >= 3
    'gathering'
  end
end
