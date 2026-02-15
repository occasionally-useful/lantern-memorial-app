# frozen_string_literal: true

class BiographiesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_memorial
  before_action :set_biography, only: [:show]

  def show
    respond_to do |format|
      format.html
      format.pdf { render_pdf }
    end
  end

  def create
    # Check if there are enough memories to generate a biography
    if @memorial.memories.with_transcript.count < 1
      redirect_to @memorial, alert: 'Need at least one transcribed memory to generate a biography.'
      return
    end

    # Create a new biography record
    biography = @memorial.biographies.create!(status: 'generating')

    # Queue the biography generation job
    GenerateBiographyJob.perform_later(biography.id)

    redirect_to @memorial, notice: 'Biography generation started. This may take a few minutes.'
  end

  private

  def set_memorial
    @memorial = current_user.memorials.find(params[:memorial_id])
  end

  def set_biography
    @biography = @memorial.biographies.find(params[:id])
  end

  def render_pdf
    # PDF generation would go here (using prawn or similar)
    # For MVP, just redirect back
    redirect_to memorial_biography_path(@memorial, @biography), alert: 'PDF export coming soon.'
  end
end
