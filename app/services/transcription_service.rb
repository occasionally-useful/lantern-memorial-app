# frozen_string_literal: true

class TranscriptionService
  WHISPER_API_URL = ENV.fetch('WHISPER_API_URL', 'http://whisper:5000/transcribe')

  class << self
    def transcribe(audio_url)
      # audio_url is the path accessible to the Whisper container
      # e.g., /rails/storage/audio/uuid.webm
      
      response = HTTParty.post(
        WHISPER_API_URL,
        body: { audio_path: audio_url }.to_json,
        headers: { 'Content-Type' => 'application/json' },
        timeout: 300 # 5 minutes for long recordings
      )

      if response.success?
        response.parsed_response['transcript']
      else
        raise "Transcription failed: #{response.body}"
      end
    rescue Errno::ECONNREFUSED
      # Fallback: If Whisper service is down, mark as needing manual transcription
      Rails.logger.warn("Whisper service unavailable, audio queued for later")
      raise "Transcription service unavailable"
    end
  end
end
