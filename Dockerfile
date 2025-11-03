FROM golang:alpine AS builder
WORKDIR /
ADD go.mod .
ADD go.sum .
RUN apk update && apk add --no-cache git tzdata ca-certificates gcc libtool make musl-dev protoc

USER root 
RUN go mod download
RUN touch .env
ADD . .
RUN CGO_ENABLED=0 GOOS=linux go build -o tooling-test
FROM scratch
# COPY .env /
COPY --from=builder /usr/share/zoneinfo /usr/share/zoneinfo
COPY --from=builder .env .env
# Run the binary.
ENTRYPOINT ["/tooling-test"]
EXPOSE 8080
