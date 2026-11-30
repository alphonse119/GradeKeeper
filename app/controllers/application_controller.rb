class ApplicationController < ActionController::Base
  allow_browser versions: :modern

  helper_method :current_user

  def current_user
    User.find_by(id: session[:user_id])
  end

  def require_login
    if current_user.nil?
      redirect_to login_path
    end
  end

  def require_instructor
    if current_user.nil?
      redirect_to login_path
    elsif current_user.role != "instructor"
      redirect_to student_dashboard_path
    end
  end

  def require_student
    if current_user.nil?
      redirect_to login_path
    elsif current_user.role != "student"
      redirect_to instructor_path
    end
  end
end