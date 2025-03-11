module ApplicationHelper
  def has_searched?
    return false unless params[:search]

    params[:search].values.reject(&:blank?).any?
  end
end
