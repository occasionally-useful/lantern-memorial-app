# frozen_string_literal: true

class BiographyService
  CLAUDE_API_URL = 'https://api.anthropic.com/v1/messages'
  
  class << self
    def generate(name:, birth_date:, death_date:, description:, memories:)
      prompt = build_prompt(name, birth_date, death_date, description, memories)
      
      response = HTTParty.post(
        CLAUDE_API_URL,
        headers: {
          'Content-Type' => 'application/json',
          'x-api-key' => ENV.fetch('ANTHROPIC_API_KEY'),
          'anthropic-version' => '2023-06-01'
        },
        body: {
          model: 'claude-sonnet-4-20250514',
          max_tokens: 4096,
          messages: [{ role: 'user', content: prompt }]
        }.to_json,
        timeout: 120
      )

      if response.success?
        response.parsed_response.dig('content', 0, 'text')
      else
        raise "Biography generation failed: #{response.body}"
      end
    end

    private

    def build_prompt(name, birth_date, death_date, description, memories)
      years = if birth_date && death_date
        "(#{birth_date.year}–#{death_date.year})"
      else
        ""
      end

      <<~PROMPT
        You are a sensitive, skilled biographer creating a memorial tribute. Your task is to weave together the following memories about #{name} #{years} into a cohesive, beautiful biography.

        #{description.present? ? "About #{name}: #{description}\n" : ""}

        Below are memories shared by friends and family. Each memory captures a moment, a quality, or an experience with #{name}. Your job is to:

        1. Weave these memories into a flowing narrative that celebrates their life
        2. Find common themes and qualities that emerge from multiple memories
        3. Preserve the unique voice and perspective of each contributor where appropriate
        4. Create a warm, hopeful tone that honors the person without being saccharine
        5. Organize the biography thematically rather than chronologically when it serves the narrative better
        6. Include direct quotes from memories when they're particularly poignant or revealing

        Write in a literary style appropriate for a memorial biography—warm, contemplative, and celebratory. The biography should feel like a loving portrait painted with words.

        ---

        MEMORIES FROM LOVED ONES:

        #{memories}

        ---

        Please write the memorial biography for #{name}. Aim for approximately 800-1200 words.
      PROMPT
    end
  end
end
