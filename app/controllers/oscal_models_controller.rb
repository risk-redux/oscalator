class OscalModelsController < ApplicationController
  before_action :set_oscal_model, only: %i[ show edit update destroy ]

  def index
    @oscal_models = OscalModel.all
  end

  def show
  end

  def new
    @oscal_model = OscalModel.new
  end

  def create
    @oscal_model = OscalModel.new(oscal_model_params)
    if @oscal_model.save
      redirect_to oscal_models_path
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @oscal_model.update(oscal_model_params)
      redirect_to oscal_models_path
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @oscal_model.destroy
    
    redirect_to oscal_models_path
  end

  private

  def set_oscal_model
    @oscal_model = OscalModel.find(params[:id])
  end

  def oscal_model_params
    params.expect(oscal_model: [ :title, :oscal_layer_id, :description, :current_state, :version, :xml_node ])
  end
end
