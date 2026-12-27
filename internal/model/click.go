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
	// AI names the assistant whose bot this is, or whose chat a person came from.
	AI string `json:"ai"`
}

type Location struct {
	Country string `json:"country"`
	// Region and City are kept for older clicks; new clicks only have a country.
	Region string `json:"region"`
	City   string `json:"city"`
}
