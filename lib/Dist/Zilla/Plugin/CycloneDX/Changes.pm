package Dist::Zilla::Plugin::CycloneDX::Changes;

use 5.020;

use Moose;
with qw/Dist::Zilla::Role::CycloneDXSource Dist::Zilla::Role::TextTemplate/;
use MooseX::Types::Moose 'Str';
use namespace::autoclean;
use experimental qw/signatures postderef/;

use SBOM::CycloneDX::Attachment;
use SBOM::CycloneDX::Note;
use SBOM::CycloneDX::ReleaseNotes;

use CPAN::Changes;

has changelog => (
	is => 'ro',
	isa => Str,
	default => 'Changes',
);

sub find_file($self, $name) {
	my ($file) = grep { $_->name eq $name } $self->zilla->files->@*;
	return $file;
}

sub add_to_bom($self, $bom) {
	my $changes_file = $self->find_file($self->changelog);
	my $changes_template = $changes_file->encoded_content;
	my $changes_content = $self->fill_in_string($changes_template, { NEXT => $self->zilla->version });
	my $changes = CPAN::Changes->load_string($changes_content);
	my $current = $changes->find_release($self->zilla->version);

	my $version = version->new($self->zilla->version);
	my $type = $changes->releases == 1 || $version->numify == int $version->numify ? 'major' : 'minor';

	my $note_text = join "\n", map { "- " . $_->text } $current->entries->@*;

	my $attachment = SBOM::CycloneDX::Attachment->new(
		content      => $note_text,
		content_type => 'text/plain',
	);

	my $note = SBOM::CycloneDX::Note->new(
		locale => 'en',
		text   => $attachment,
	);

	my $release_notes = SBOM::CycloneDX::ReleaseNotes->new(
		type  => $type,
		notes => [ $note ],
	);

	$bom->metadata->component->release_notes($release_notes);

	return;
}

1;

# ABSTRACT: Add current changelog entry to CycloneDX release notes
