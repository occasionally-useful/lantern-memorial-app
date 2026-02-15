# frozen_string_literal: true

class ContributeController < ApplicationController
  before_action :set_contributor_by_token
  before_action :check_link_active, except: [:thank_you]

  def show
    @memorial = @contributor.memorial
    @creator = @memorial.user
    @relationships = contributor_relationships
  end

  def start
    @contributor.update(
      name: params[:contributor][:name],
      email: params[:contributor][:email],
      relationship: params[:contributor][:relationship],
      send_biography: params[:contributor][:send_biography] == '1',
      status: 'recording',
      first_access_at: @contributor.first_access_at || Time.current
    )
    
    redirect_to contribute_record_path(@contributor.token)
  end

  def record
    @memorial = @contributor.memorial
    @contributor.update(last_access_at: Time.current)
  end

  def upload
    @memorial = @contributor.memorial
    
    memory = @contributor.memories.create!(
      memorial: @memorial,
      audio_url: params[:audio_url],
      transcript: params[:transcript],
      duration_seconds: params[:duration].to_i,
      recorded_at: Time.current,
      status: 'complete',
      exchanges: JSON.parse(params[:exchanges] || '[]')
    )
    
    @contributor.update(
      sessions_used: @contributor.sessions_used + 1,
      status: 'completed'
    )
    
    # Trigger transcription job if needed
    TranscribeMemoryJob.perform_later(memory.id) if memory.audio_url.present?
    
    redirect_to contribute_thank_you_path(@contributor.token)
  end

  def thank_you
    @memorial = @contributor.memorial
  end

  private

  def set_contributor_by_token
    @contributor = Contributor.find_by!(token: params[:token])
  rescue ActiveRecord::RecordNotFound
    render plain: "This link is not valid.", status: :not_found
  end

  def check_link_active
    unless @contributor.link_active?
      render plain: "This link has been deactivated.", status: :gone
    end
  end

  def contributor_relationships
    [
      ['Spouse/Partner', 'spouse'],
      ['Child', 'child'],
      ['Parent', 'parent'],
      ['Sibling', 'sibling'],
      ['Grandchild', 'grandchild'],
      ['Friend', 'friend'],
      ['Colleague', 'colleague'],
      ['Other', 'other']
    ]
  end
end
