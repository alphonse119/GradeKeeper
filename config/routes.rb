Rails.application.routes.draw do

  root "welcome#index"
  get "welcome", to: "welcome#index"

  get "login", to: "sessions#new"
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy"

  get "instructor", to: "instructor#index"
  get "student", to: "student#index", as: :student_dashboard
  get "student/grades/:id", to: "student#grades", as: :student_grades

  get "profile", to: "instructor#edit"
  patch "profile", to: "instructor#update"

  resources :courses do
    resources :enrollments, only: [:index, :create, :destroy] do
      resources :grades, only: [:index, :create, :edit, :update, :destroy]
    end

    resources :assessments, only: [:index, :create, :edit, :update, :destroy]
  end

  resources :students
  get "api/transcript/:student_id", to: "api#transcript"
  post "api/grades", to: "api#submit_grade"
end