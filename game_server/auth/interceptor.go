package auth

import (
	"context"
	"strings"

	"google.golang.org/grpc"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/metadata"
	"google.golang.org/grpc/status"
)

type contextKey string

const (
	playerContextKey contextKey = "authenticated_player"
)

var publicUnaryMethods = map[string]bool{
	"/app.henrix.treble.remote.RemoteGameService/Register":       true,
	"/app.henrix.treble.remote.RemoteGameService/Login":          true,
	"/app.henrix.treble.remote.RemoteGameService/FederatedLogin": true,
}

// UnaryAuthInterceptor validates JWT tokens on unary gRPC requests.
func UnaryAuthInterceptor(secret string) grpc.UnaryServerInterceptor {
	return func(
		ctx context.Context,
		req interface{},
		info *grpc.UnaryServerInfo,
		handler grpc.UnaryHandler,
	) (interface{}, error) {
		if publicUnaryMethods[info.FullMethod] ||
			strings.HasPrefix(info.FullMethod, "/grpc.health.v1.Health/") ||
			strings.HasPrefix(info.FullMethod, "/grpc.reflection.") {
			return handler(ctx, req)
		}

		claims, err := extractClaimsFromContext(ctx, secret)
		if err != nil {
			return nil, status.Errorf(codes.Unauthenticated, "authentication required: %v", err)
		}

		ctx = context.WithValue(ctx, playerContextKey, claims)
		return handler(ctx, req)
	}
}

// StreamAuthInterceptor extracts token from stream metadata if available.
func StreamAuthInterceptor(secret string) grpc.StreamServerInterceptor {
	return func(
		srv interface{},
		ss grpc.ServerStream,
		info *grpc.StreamServerInfo,
		handler grpc.StreamHandler,
	) error {
		ctx := ss.Context()
		claims, err := extractClaimsFromContext(ctx, secret)
		if err == nil && claims != nil {
			wrapped := newWrappedStream(ss, context.WithValue(ctx, playerContextKey, claims))
			return handler(srv, wrapped)
		}
		// If not in metadata, stream handler can authenticate via JoinToken event
		return handler(srv, ss)
	}
}

// PlayerFromContext retrieves authenticated PlayerClaims from context.
func PlayerFromContext(ctx context.Context) (*PlayerClaims, bool) {
	claims, ok := ctx.Value(playerContextKey).(*PlayerClaims)
	return claims, ok
}

// ContextWithPlayer attaches PlayerClaims to a context.
func ContextWithPlayer(ctx context.Context, claims *PlayerClaims) context.Context {
	return context.WithValue(ctx, playerContextKey, claims)
}

func extractClaimsFromContext(ctx context.Context, secret string) (*PlayerClaims, error) {
	md, ok := metadata.FromIncomingContext(ctx)
	if !ok {
		return nil, ErrInvalidToken
	}

	var tokenStr string
	if authHeaders := md.Get("authorization"); len(authHeaders) > 0 {
		authHeader := authHeaders[0]
		if strings.HasPrefix(strings.ToLower(authHeader), "bearer ") {
			tokenStr = authHeader[7:]
		} else {
			tokenStr = authHeader
		}
	} else if tokens := md.Get("x-auth-token"); len(tokens) > 0 {
		tokenStr = tokens[0]
	}

	if tokenStr == "" {
		return nil, ErrInvalidToken
	}

	return ValidateToken(tokenStr, secret)
}

type wrappedStream struct {
	grpc.ServerStream
	ctx context.Context
}

func newWrappedStream(s grpc.ServerStream, ctx context.Context) grpc.ServerStream {
	return &wrappedStream{ServerStream: s, ctx: ctx}
}

func (w *wrappedStream) Context() context.Context {
	return w.ctx
}
