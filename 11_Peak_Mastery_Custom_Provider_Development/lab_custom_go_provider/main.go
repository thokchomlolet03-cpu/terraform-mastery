package main

import (
	"context"
	"crypto/rand"
	"encoding/hex"
	"flag"
	"log"

	"github.com/hashicorp/terraform-plugin-framework/datasource"
	"github.com/hashicorp/terraform-plugin-framework/provider"
	"github.com/hashicorp/terraform-plugin-framework/provider/schema"
	"github.com/hashicorp/terraform-plugin-framework/providerserver"
	"github.com/hashicorp/terraform-plugin-framework/resource"
	resource_schema "github.com/hashicorp/terraform-plugin-framework/resource/schema"
	"github.com/hashicorp/terraform-plugin-framework/resource/schema/planmodifier"
	"github.com/hashicorp/terraform-plugin-framework/resource/schema/stringplanmodifier"
	"github.com/hashicorp/terraform-plugin-framework/types"
)

const version = "dev"

func main() {
	var debug bool
	flag.BoolVar(&debug, "debug", false, "run provider in debug mode")
	flag.Parse()

	opts := providerserver.ServeOpts{
		Address: "registry.terraform.io/custom/dummy",
		Debug:   debug,
	}

	err := providerserver.Serve(context.Background(), NewDummyProvider, opts)
	if err != nil {
		log.Fatal(err.Error())
	}
}

// ==============================================================================
// PROVIDER IMPLEMENTATION
// ==============================================================================
type DummyProvider struct{}

var _ provider.Provider = &DummyProvider{}

func NewDummyProvider() provider.Provider {
	return &DummyProvider{}
}

func (p *DummyProvider) Metadata(ctx context.Context, req provider.MetadataRequest, resp *provider.MetadataResponse) {
	resp.TypeName = "dummy"
	resp.Version = version
}

func (p *DummyProvider) Schema(ctx context.Context, req provider.SchemaRequest, resp *provider.SchemaResponse) {
	resp.Schema = schema.Schema{
		Description: "A custom first-principles demo provider implementing Protocol v6.",
	}
}

func (p *DummyProvider) Configure(ctx context.Context, req provider.ConfigureRequest, resp *provider.ConfigureResponse) {
	// No authentication required for mock provider
}

func (p *DummyProvider) Resources(ctx context.Context) []func() resource.Resource {
	return []func() resource.Resource{
		NewDummyServerResource,
	}
}

func (p *DummyProvider) DataSources(ctx context.Context) []func() datasource.DataSource {
	return []func() datasource.DataSource{}
}

// ==============================================================================
// RESOURCE IMPLEMENTATION: dummy_server
// ==============================================================================
type DummyServerResource struct{}

var _ resource.Resource = &DummyServerResource{}

type DummyServerModel struct {
	ID           types.String `tfsdk:"id"`
	Name         types.String `tfsdk:"name"`
	InstanceSize types.String `tfsdk:"instance_size"`
	Status       types.String `tfsdk:"status"`
}

func NewDummyServerResource() resource.Resource {
	return &DummyServerResource{}
}

func (r *DummyServerResource) Metadata(ctx context.Context, req resource.MetadataRequest, resp *resource.MetadataResponse) {
	resp.TypeName = req.ProviderTypeName + "_server"
}

func (r *DummyServerResource) Schema(ctx context.Context, req resource.SchemaRequest, resp *resource.SchemaResponse) {
	resp.Schema = resource_schema.Schema{
		Description: "Simulated bare-metal virtual server managed by custom Go provider.",
		Attributes: map[string]resource_schema.Attribute{
			"id": resource_schema.StringAttribute{
				Computed:    true,
				Description: "Allocated physical server identifier.",
				PlanModifiers: []planmodifier.String{
					stringplanmodifier.UseStateForUnknown(),
				},
			},
			"name": resource_schema.StringAttribute{
				Required:    true,
				Description: "Logical hostname of the server.",
			},
			"instance_size": resource_schema.StringAttribute{
				Required:    true,
				Description: "Compute size (e.g. small, medium, large).",
				PlanModifiers: []planmodifier.String{
					stringplanmodifier.RequiresReplace(),
				},
			},
			"status": resource_schema.StringAttribute{
				Computed:    true,
				Description: "Runtime status of the simulated server.",
			},
		},
	}
}

func (r *DummyServerResource) Create(ctx context.Context, req resource.CreateRequest, resp *resource.CreateResponse) {
	var plan DummyServerModel
	diags := req.Plan.Get(ctx, &plan)
	resp.Diagnostics.Append(diags...)
	if resp.Diagnostics.HasError() {
		return
	}

	// Generate simulated physical hardware ID (e.g. srv-7a8b9c)
	b := make([]byte, 4)
	if _, err := rand.Read(b); err != nil {
		resp.Diagnostics.AddError(
			"Unable to allocate server ID",
			"The operating system cryptographic random source failed: "+err.Error(),
		)
		return
	}
	allocatedID := "srv-" + hex.EncodeToString(b)

	plan.ID = types.StringValue(allocatedID)
	plan.Status = types.StringValue("RUNNING")

	diags = resp.State.Set(ctx, &plan)
	resp.Diagnostics.Append(diags...)
}

func (r *DummyServerResource) Read(ctx context.Context, req resource.ReadRequest, resp *resource.ReadResponse) {
	var state DummyServerModel
	diags := req.State.Get(ctx, &state)
	resp.Diagnostics.Append(diags...)
	if resp.Diagnostics.HasError() {
		return
	}

	// This learning provider has no remote API to refresh. Preserve state exactly.
	// A production Read method would fetch the object and translate its response.
	diags = resp.State.Set(ctx, &state)
	resp.Diagnostics.Append(diags...)
}

func (r *DummyServerResource) Update(ctx context.Context, req resource.UpdateRequest, resp *resource.UpdateResponse) {
	var state DummyServerModel
	diags := req.State.Get(ctx, &state)
	resp.Diagnostics.Append(diags...)
	if resp.Diagnostics.HasError() {
		return
	}

	var plan DummyServerModel
	diags = req.Plan.Get(ctx, &plan)
	resp.Diagnostics.Append(diags...)
	if resp.Diagnostics.HasError() {
		return
	}

	// Computed identity is not configuration. Preserve it from prior state while
	// applying the mutable attributes proposed in the plan.
	plan.ID = state.ID
	plan.Status = types.StringValue("UPDATED_IN_PLACE")
	diags = resp.State.Set(ctx, &plan)
	resp.Diagnostics.Append(diags...)
}

func (r *DummyServerResource) Delete(ctx context.Context, req resource.DeleteRequest, resp *resource.DeleteResponse) {
	// Resource destroyed from state
}
