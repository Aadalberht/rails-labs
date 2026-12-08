require "digest/md5"

module UsersHelper
  def gravatar_for(user, size: 80)
    id = Digest::MD5.hexdigest(user.email.downcase)
    image_tag("https://secure.gravatar.com/avatar/#{id}?s=#{size}&d=identicon",
              alt: "", class: "gravatar", width: size, height: size)
  end
end
