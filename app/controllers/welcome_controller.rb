class WelcomeController < ApplicationController
  def index
    year = Date.current.year

    if Date.current.month >= 8
      @semesters = [
        "Fall #{year}",
        "Spr #{year}",
        "Fall #{year - 1}",
        "Spr #{year - 1}",
        "Fall #{year - 2}"
      ]
    else
      @semesters = [
        "Spr #{year}",
        "Fall #{year - 1}",
        "Spr #{year - 1}",
        "Fall #{year - 2}",
        "Spr #{year - 2}"
      ]
    end

    @courses = Course.where(semester: @semesters)
  end
end