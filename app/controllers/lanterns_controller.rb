# frozen_string_literal: true

class LanternsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_memorial, only: [:show, :wizard, :update_wizard]

  def new
    @memorial = Memorial.new(wizard_step: 1)
  end

  def create
    @memorial = current_user.memorials.build(memorial_params)
    @memorial.wizard_step = 1
    @memorial.status = 'draft'
    
    if @memorial.save
      redirect_to wizard_lantern_path(@memorial), notice: "Let's set up your lantern!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    redirect_to dashboard_path(memorial_id: @memorial.id)
  end

  def wizard
    @step = @memorial.wizard_step
  end

  def update_wizard
    @step = params[:step].to_i
    
    if @memorial.update(wizard_step_params)
      if params[:direction] == 'back'
        @memorial.update(wizard_step: [@step - 1, 1].max)
        redirect_to wizard_lantern_path(@memorial)
      elsif @step >= 4 && params[:activate]
        @memorial.update(status: 'active', activated_at: Time.current, wizard_step: 4)
        redirect_to dashboard_path, notice: "Your lantern is now glowing! 🏮"
      else
        @memorial.update(wizard_step: [@step + 1, 4].min)
        redirect_to wizard_lantern_path(@memorial)
      end
    else
      render :wizard, status: :unprocessable_entity
    end
  end

  private

  def set_memorial
    @memorial = current_user.memorials.find(params[:id])
  end

  def memorial_params
    params.require(:memorial).permit(:name)
  end

  def wizard_step_params
    params.require(:memorial).permit(
      :name, :nickname, :about_text, :photo_url,
      :birthplace, :birth_date, :birth_date_approximate,
      :death_date,
      places: [:city, :years],
      key_people: [:name, :relationship],
      seed_questions: []
    )
  end
end
