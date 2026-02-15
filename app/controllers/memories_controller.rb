# frozen_string_literal: true

class MemoriesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_memorial
  before_action :set_memory, except: [:index]
  before_action :authorize_memorial!

  def index
    @memories = @memorial.memories.includes(:contributor).order(created_at: :desc)
  end

  def show
  end

  def update
    if @memory.update(memory_params)
      redirect_to memorial_memory_path(@memorial, @memory), notice: "Memory updated."
    else
      render :show, status: :unprocessable_entity
    end
  end

  def destroy
    @memory.destroy
    redirect_to transcripts_memorial_path(@memorial), notice: "Memory removed."
  end

  def save_edits
    # Store original if not already stored
    @memory.original_transcript ||= @memory.transcript
    
    if params[:transcript].present?
      @memory.update(
        transcript: params[:transcript],
        edited_at: Time.current
      )
    elsif params[:exchanges].present?
      exchanges = params[:exchanges].values.map do |ex|
        {
          'question' => ex[:question],
          'response' => ex[:response],
          'timestamp' => ex[:timestamp]
        }
      end
      @memory.update(
        exchanges: exchanges,
        edited_at: Time.current
      )
    end
    
    redirect_to memorial_memory_path(@memorial, @memory), notice: "Changes saved."
  end

  def revert
    if @memory.original_transcript.present?
      @memory.update(
        transcript: @memory.original_transcript,
        original_transcript: nil,
        edited_at: nil
      )
    end
    
    redirect_to memorial_memory_path(@memorial, @memory), notice: "Reverted to original."
  end

  private

  def set_memorial
    @memorial = Memorial.find(params[:memorial_id])
  end

  def set_memory
    @memory = @memorial.memories.find(params[:id])
  end

  def authorize_memorial!
    unless @memorial.user_id == current_user.id
      redirect_to dashboard_path, alert: "Not authorized."
    end
  end

  def memory_params
    params.require(:memory).permit(:transcript, :original_transcript, exchanges: [:question, :response, :timestamp])
  end
end
