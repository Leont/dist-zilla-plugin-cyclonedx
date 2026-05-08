package Dist::Zilla::Role::CycloneDXSource;

use 5.020;

use Moose::Role;
with 'Dist::Zilla::Role::Plugin';

use experimental 'signatures';

sub add_to_bom($self, $cyclone) {
	return;
}

sub cyclonedx_dist($self) {
	return ref($self) =~ s/::/-/gr;
}

sub cyclonedx_resources($self) {
	return {};
}

1;

# ABSTRACT: A role for plugins that adds information to the CycloneDX SBOM

=head1 DESCRIPTION

=method add_to_bom

This method, taking a single L<SBOM::CycloneDX|SBOM::CycloneDX> object as argument. This can be manipulated, typically to add information to it.
