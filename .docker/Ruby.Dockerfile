FROM ruby:latest AS base
WORKDIR /opt/rune
COPY . .
RUN mkdir -p logs
RUN gem install bundler && \
    bundle config set deployment true && \
    bundle install

FROM base AS game_server
EXPOSE 43594
EXPOSE 43595
CMD ["bundle", "exec", "rake", "rune:game_server"]
