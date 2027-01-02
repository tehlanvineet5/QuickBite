module Admin
  class LocationsController < BaseController
    before_action :set_location, only: [ :edit, :update, :destroy, :set_default ]

    def index
      @all_locations = Location.order(default_location: :desc, name: :asc).load

      @q = Location.ransack(params[:q])

      @locations = if params[:q].blank?
        @all_locations
      else
        @q.result.order(default_location: :desc, name: :asc).load
      end
    end
    def new
      @location = Location.new
    end

    def create
      @location = Location.new(location_params)

      if @location.save
        redirect_to admin_locations_path,
                    notice: "Location created successfully.",
                    status: :see_other
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if @location.update(location_params)
        redirect_to admin_locations_path,
                    notice: "Location updated successfully.",
                    status: :see_other
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      if @location.destroy
        redirect_to admin_locations_path,
                    notice: "Location deleted successfully.",
                    status: :see_other
      else
        redirect_to admin_locations_path,
                    alert: @location.errors.full_messages.to_sentence,
                    status: :see_other
      end
    end

    def set_default
      @location.make_default!

      redirect_to admin_locations_path,
                  notice: "Default location updated successfully.",
                  status: :see_other
    rescue ActiveRecord::RecordInvalid => e
      redirect_to admin_locations_path,
                  alert: e.record.errors.full_messages.to_sentence,
                  status: :see_other
    end

    private

    def set_location
      @location = Location.find(params[:id])
    end

    def location_params
      params.require(:location).permit(
        :name,
        :address,
        :opening_time,
        :closing_time,
        :pickup_capacity
      )
    end
  end
end
