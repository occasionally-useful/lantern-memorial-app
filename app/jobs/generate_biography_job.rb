# frozen_string_literal: true

class GenerateBiographyJob < ApplicationJob
  queue_as :default

  def perform(biography_id)
    biography = Biography.find(biography_id)
    memorial = biography.memorial
    
    begin
      # Gather all transcribed memories
      memories = memorial.memories.with_transcript.includes(:contributor)
      
      # Build the prompt with all memories
      memories_text = memories.map do |memory|
        contributor_name = memory.contributor&.name || 'Anonymous'
        "### Memory from #{contributor_name}\n#{memory.transcript}"
      end.join("\n\n---\n\n")

      # Generate the biography using Claude
      content = BiographyService.generate(
        name: memorial.name,
        birth_date: memorial.birth_date,
        death_date: memorial.death_date,
        description: memorial.description,
        memories: memories_text
      )
      
      biography.update!(
        content: content,
        status: 'complete'
      )
    rescue => e
      Rails.logger.error("Biography generation failed for #{biography_id}: #{e.message}")
      biography.update!(status: 'failed')
    end
  end
end
