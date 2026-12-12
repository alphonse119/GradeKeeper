class User < ApplicationRecord
  has_secure_password

  has_many :enrollments, dependent: :destroy
  has_many :courses, through: :enrollments

  validates :name, :surname, presence: true, length: { maximum: 30 }

  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }

  validates :password, length: { minimum: 8 }, allow_nil: true

  validates :role, inclusion: { in: ["instructor", "student"] }

  validate :full_name_length
  validate :password_complexity

  def full_name_length
    if name.to_s.length + surname.to_s.length > 50
      errors.add(:base, "Full name cannot exceed 50 characters")
    end
  end

  def password_complexity
    return unless password.present?

    unless password.match?(/[A-Z]/) && password.match?(/[a-z]/) && password.match?(/[0-9]/)
      errors.add(:password, "Must contain uppercase, lowercase and numerical characters")
    end
  end
end
