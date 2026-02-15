# frozen_string_literal: true

class TranscribeMemoryJob < ApplicationJob
  queue_as :default

  def perform(memory_id)
    memory = Memory.find(memory_id)
    return if memory.status == 'complete'

    memory.update!(status: 'transcribing')

    begin
      # Call the Python transcription service
      transcript = TranscriptionService.transcribe(memory.audio_url)
      
      memory.update!(
        transcript: transcript,
        status: 'complete'
      )
    rescue => e
      Rails.logger.error("Transcription failed for memory #{memory_id}: #{e.message}")
      memory.update!(status: 'failed')
    end
  end
end
