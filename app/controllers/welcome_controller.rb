class WelcomeController < ApplicationController
  def index
    year = Date.current.year

    if Date.current.month >= 8
      @semesters = [
        "Fall #{year}",
        "Spring #{year}",
        "Fall #{year - 1}",
        "Spring #{year - 1}",
        "Fall #{year - 2}"
      ]
    else
      @semesters = [
        "Spring #{year}",
        "Fall #{year - 1}",
        "Spring #{year - 1}",
        "Fall #{year - 2}",
        "Spring #{year - 2}"
      ]
    end

    @courses = Course.where(semester: @semesters)
  end
end