package model

// User is a person with an account. Accounts made before sign-up asked for a
// name have empty ones.
type User struct {
	ID         int64  `json:"id"`
	Email      string `json:"email"`
	FirstName  string `json:"firstName"`
	LastName   string `json:"lastName"`
	Phone      string `json:"phone"` // digits with an optional leading +, or empty
	APIEnabled bool   `json:"apiEnabled"`
	MCPEnabled bool   `json:"mcpEnabled"`
}
