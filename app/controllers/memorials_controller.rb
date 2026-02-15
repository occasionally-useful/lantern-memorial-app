# frozen_string_literal: true

class MemorialsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_memorial, except: [:index, :new, :create]
  before_action :authorize_memorial!, except: [:index, :new, :create]

  def index
    @memorials = current_user.memorials.includes(:contributors, :memories)
  end

  def show
    @stats = calculate_stats
    @recent_activity = build_activity_feed
  end

  def new
    redirect_to new_lantern_path
  end

  def create
    redirect_to new_lantern_path
  end

  def edit
    # Uses the wizard for editing
    redirect_to wizard_lantern_path(@memorial)
  end

  def update
    if @memorial.update(memorial_params)
      redirect_to memorial_path(@memorial), notice: "Memorial updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @memorial.destroy
    redirect_to dashboard_path, notice: "Memorial has been deleted."
  end

  # Transcripts listing
  def transcripts
    @memories = @memorial.memories.includes(:contributor).order(created_at: :desc)
  end

  # Contributors listing
  def contributors_list
    @contributors = @memorial.contributors.order(created_at: :desc)
  end

  # Share links management
  def share_links
    @contributors = @memorial.contributors.order(created_at: :desc)
  end

  def create_link
    contributor = @memorial.contributors.create!(
      name: "Invited #{Time.current.strftime('%b %d')}",
      preset_relationship: params[:relationship],
      personal_note: params[:personal_note],
      session_limit: params[:session_limit].presence&.to_i,
      link_active: true
    )
    
    respond_to do |format|
      format.html { redirect_to share_links_memorial_path(@memorial), notice: "New invite link created!" }
      format.json { render json: { token: contributor.token, url: contribute_url(contributor.token) } }
    end
  end

  def deactivate_link
    contributor = @memorial.contributors.find(params[:contributor_id])
    contributor.update!(link_active: false)
    
    redirect_to share_links_memorial_path(@memorial), notice: "Link deactivated."
  end

  # Settings page
  def settings
  end

  def update_settings
    if @memorial.update(settings_params)
      redirect_to settings_memorial_path(@memorial), notice: "Settings updated."
    else
      render :settings, status: :unprocessable_entity
    end
  end

  # Biography generation
  def generate_biography
    version = (@memorial.biographies.maximum(:version) || 0) + 1
    biography = @memorial.biographies.create!(
      version: version,
      status: 'generating',
      content: nil
    )
    
    GenerateBiographyJob.perform_later(biography.id)
    
    redirect_to memorial_path(@memorial), notice: "Biography generation started!"
  end

  # Data export
  def export_data
    # Generate ZIP file with all data
    send_data generate_export_zip, 
      filename: "#{@memorial.name.parameterize}-export-#{Date.current}.zip",
      type: 'application/zip'
  end

  private

  def set_memorial
    @memorial = Memorial.find(params[:id])
  end

  def authorize_memorial!
    unless @memorial.user_id == current_user.id
      redirect_to dashboard_path, alert: "Not authorized."
    end
  end

  def memorial_params
    params.require(:memorial).permit(
      :name, :nickname, :about_text, :photo_url,
      :birthplace, :birth_date, :birth_date_approximate, :death_date,
      :published
    )
  end

  def settings_params
    params.require(:memorial).permit(
      :notify_on_memory, :notify_on_complete, :notify_on_biography,
      :name, :nickname, :about_text, :photo_url
    )
  end

  def calculate_stats
    {
      contributors_count: @memorial.contributors.where.not(status: 'invited').count,
      contributors_target: 9,
      sessions_count: @memorial.memories.count,
      total_minutes: (@memorial.memories.sum(:duration_seconds).to_i / 60.0).round
    }
  end

  def build_activity_feed
    activities = []
    
    @memorial.memories.includes(:contributor).order(created_at: :desc).limit(10).each do |memory|
      activities << {
        type: 'memory',
        user: memory.contributor&.name || 'Someone',
        relationship: memory.contributor&.relationship,
        action: 'recorded a memory',
        timestamp: memory.created_at
      }
    end
    
    @memorial.biographies.order(created_at: :desc).limit(3).each do |bio|
      activities << {
        type: 'biography',
        user: 'Lantern',
        action: "generated biography v#{bio.version}",
        timestamp: bio.created_at
      }
    end
    
    activities.sort_by { |a| a[:timestamp] }.reverse.take(10)
  end

  def generate_export_zip
    require 'zip'
    
    Zip::OutputStream.write_buffer do |zip|
      # Add memorial info
      zip.put_next_entry("memorial.json")
      zip.write(@memorial.to_json)
      
      # Add transcripts
      @memorial.memories.each_with_index do |memory, i|
        zip.put_next_entry("transcripts/#{i + 1}_#{memory.contributor&.name&.parameterize || 'anonymous'}.txt")
        zip.write(memory.transcript || '')
      end
      
      # Add latest biography
      if (bio = @memorial.latest_biography)
        zip.put_next_entry("biography.txt")
        zip.write(bio.content || '')
      end
    end.string
  end
end
