package model

type Click struct {
	Location
	Referrer  string `json:"referrer"`
	Source    string `json:"source"`
	Campaign  string `json:"campaign"`
	Device    string `json:"device"`
	Browser   string `json:"browser"`
	OS        string `json:"os"`
	Automated bool   `json:"automated"`
}

type Location struct {
	Country string `json:"country"`
	Region  string `json:"region"`
	City    string `json:"city"`
}
