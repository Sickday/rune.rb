FROM ruby:latest AS base
WORKDIR /opt/rune
COPY . .
RUN mkdir logs
RUN gem install bundler && bundle install

FROM base AS game_server
EXPOSE 43594
CMD ["bundle", "exec", "rake", "rune:game_server"]

FROM base AS update_server
EXPOSE 43595
EXPOSE 43596
CMD ["bundle", "exec", "rake", "rune:update_server"]